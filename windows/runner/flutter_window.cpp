#include "flutter_window.h"

#include <endpointvolume.h>
#include <mmdeviceapi.h>
#include <wrl/client.h>

#include <algorithm>
#include <cstdlib>
#include <cmath>
#include <optional>

#include "flutter/generated_plugin_registrant.h"
#include "mpv/display_mode_manager.h"
#include "mpv/mpv_plugin.h"

// Wakes the platform thread to collect Google TV remote voice events.
static constexpr UINT kAtvvEventsMessage = WM_APP + 0x0610;
// Key repeat for a held TV-remote d-pad button.
static constexpr UINT_PTR kRemoteRepeatTimer = 0x0611;
// A volume key caught by the low-level keyboard hook (PLAN_SHA_100):
// wparam = virtual key, lparam = 1 pressed / 0 released.
static constexpr UINT kVolumeKeyMessage = WM_APP + 0x0612;
// A volume key from the remote via the PlezyRemoteKeys filter driver
// (PLAN_SHA_107): wparam = virtual key, lparam = 1 pressed / 0 released.
static constexpr UINT kDriverVolumeKeyMessage = WM_APP + 0x0613;
static void InjectKey(WORD vk, bool down);

static constexpr wchar_t kWindowPlacementKey[] = L"Software\\Plezy";
static constexpr wchar_t kWindowPlacementValue[] = L"WindowPlacement";

static UINT_PTR g_saveTimerId = 0;
static HWND g_mainHwnd = nullptr;
// When true, WM_WINDOWPOSCHANGED should not persist placement. Used while a
// native fullscreen toggle is in flux so we don't record the fullscreen rect
// as the user's last "normal" placement.
static bool g_suppressPlacementSave = false;

static void SaveWindowPlacement(HWND hwnd);

static void CALLBACK SaveTimerProc(HWND, UINT, UINT_PTR, DWORD) {
  if (g_mainHwnd) SaveWindowPlacement(g_mainHwnd);
  KillTimer(nullptr, g_saveTimerId);
  g_saveTimerId = 0;
}

static void WriteWindowPlacement(const WINDOWPLACEMENT& wp) {
  HKEY hKey;
  if (RegCreateKeyExW(
          HKEY_CURRENT_USER, kWindowPlacementKey, 0, nullptr, REG_OPTION_NON_VOLATILE, KEY_WRITE, nullptr, &hKey,
          nullptr) == ERROR_SUCCESS) {
    RegSetValueExW(hKey, kWindowPlacementValue, 0, REG_BINARY, reinterpret_cast<const BYTE*>(&wp), sizeof(wp));
    RegCloseKey(hKey);
  }
}

// GetWindowPlacement with Aero Snap folded in. A snapped window is "arranged":
// Windows keeps the pre-snap rect in rcNormalPosition and still reports
// SW_SHOWNORMAL, so persisting the raw placement restores the window where it
// was *before* the snap. Substitute the on-screen rect instead; there is no
// API to re-enter the snapped state, so relaunch lands a normal window on the
// same rect. IsWindowArranged is exported by user32 since Windows 10 1903 but
// has no header/import-lib declaration; older builds fall through unchanged.
static bool QueryWindowPlacement(HWND hwnd, WINDOWPLACEMENT* wp) {
  wp->length = sizeof(*wp);
  if (!GetWindowPlacement(hwnd, wp)) return false;

  using IsWindowArrangedFn = BOOL(WINAPI*)(HWND);
  static const IsWindowArrangedFn is_window_arranged =
      reinterpret_cast<IsWindowArrangedFn>(GetProcAddress(GetModuleHandleW(L"user32.dll"), "IsWindowArranged"));
  if (!is_window_arranged || IsIconic(hwnd) || IsZoomed(hwnd) || !is_window_arranged(hwnd)) return true;

  // rcNormalPosition uses the window monitor's workspace inset, not the
  // primary work area's screen origin. LoadWindowPlacement reverses this.
  RECT rect{};
  if (!GetWindowRect(hwnd, &rect)) return true;
  MONITORINFO mi{};
  mi.cbSize = sizeof(mi);
  if (!GetMonitorInfoW(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST), &mi)) return true;
  OffsetRect(&rect, mi.rcMonitor.left - mi.rcWork.left, mi.rcMonitor.top - mi.rcWork.top);
  wp->rcNormalPosition = rect;
  return true;
}

static void SaveWindowPlacement(HWND hwnd) {
  // Never persist a hidden window: the exit path hides the window before its
  // multi-second teardown, and a save landing in that gap would record
  // SW_HIDE over the user's real show state.
  if (!IsWindowVisible(hwnd)) return;
  WINDOWPLACEMENT wp{};
  if (!QueryWindowPlacement(hwnd, &wp)) return;
  WriteWindowPlacement(wp);
}

// Loads the saved WINDOWPLACEMENT and applies it while keeping the window
// hidden; the first-frame callback in OnCreate performs the single show.
// Returns whether the window should be shown maximized.
static bool LoadWindowPlacement(HWND hwnd) {
  HKEY hKey;
  if (RegOpenKeyExW(HKEY_CURRENT_USER, kWindowPlacementKey, 0, KEY_READ, &hKey) != ERROR_SUCCESS) return false;

  WINDOWPLACEMENT wp{};
  wp.length = sizeof(wp);
  DWORD size = sizeof(wp);
  bool wasMaximized = false;

  if (RegQueryValueExW(hKey, kWindowPlacementValue, nullptr, nullptr, reinterpret_cast<BYTE*>(&wp), &size) ==
          ERROR_SUCCESS &&
      size == sizeof(wp)) {
    // A window minimized away from the maximized state stores SW_SHOWMINIMIZED
    // plus WPF_RESTORETOMAXIMIZED; both spellings mean "maximized" on relaunch.
    wasMaximized = wp.showCmd == SW_SHOWMAXIMIZED || (wp.flags & WPF_RESTORETOMAXIMIZED) != 0;

    // The saved monitor may be gone (undocked laptop, powered-off TV).
    // Resolve the saved rect's monitor before reversing its workspace inset.
    // On a miss, keep the size but fall back to the default creation position
    // so the window never restores invisible.
    RECT screenRect = wp.rcNormalPosition;
    MONITORINFO mi{};
    mi.cbSize = sizeof(mi);
    bool on_screen = false;
    if (GetMonitorInfoW(MonitorFromRect(&screenRect, MONITOR_DEFAULTTONEAREST), &mi)) {
      OffsetRect(&screenRect, mi.rcWork.left - mi.rcMonitor.left, mi.rcWork.top - mi.rcMonitor.top);
      on_screen = MonitorFromRect(&screenRect, MONITOR_DEFAULTTONULL) != nullptr;
    }
    if (!on_screen) {
      // GetWindowPlacement already expresses the creation rect in its own
      // monitor's workspace, including when the default monitor has an inset.
      WINDOWPLACEMENT current{};
      current.length = sizeof(current);
      if (!GetWindowPlacement(hwnd, &current)) {
        RegCloseKey(hKey);
        return false;
      }
      const LONG width = wp.rcNormalPosition.right - wp.rcNormalPosition.left;
      const LONG height = wp.rcNormalPosition.bottom - wp.rcNormalPosition.top;
      wp.rcNormalPosition.left = current.rcNormalPosition.left;
      wp.rcNormalPosition.top = current.rcNormalPosition.top;
      wp.rcNormalPosition.right = wp.rcNormalPosition.left + width;
      wp.rcNormalPosition.bottom = wp.rcNormalPosition.top + height;
    }

    // Apply hidden. A visible showCmd here would display a blank window at
    // the restored spot before Flutter has rendered anything.
    wp.showCmd = SW_HIDE;
    SetWindowPlacement(hwnd, &wp);
  }

  RegCloseKey(hKey);
  return wasMaximized;
}

static void DebounceSaveWindowPlacement(HWND hwnd) {
  g_mainHwnd = hwnd;
  if (g_saveTimerId) KillTimer(nullptr, g_saveTimerId);
  g_saveTimerId = SetTimer(nullptr, 0, 500, SaveTimerProc);
}

FlutterWindow::FlutterWindow(const flutter::DartProject& project) : project_(project) {}

FlutterWindow::~FlutterWindow() {
  // Clear the controller before destroying its child HWND can re-enter the
  // window procedure. Implicit member destruction leaves it visible there.
  Destroy();
}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ =
      std::make_unique<flutter::FlutterViewController>(frame.right - frame.left, frame.bottom - frame.top, project_);
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());

  MpvPlayerPluginRegisterWithRegistrar(flutter_controller_->engine()->GetRegistrarForPlugin("MpvPlayerPlugin"));
  MpvAudioPlayerPluginRegisterWithRegistrar(
      flutter_controller_->engine()->GetRegistrarForPlugin("MpvAudioPlayerPlugin"));

  RegisterWindowChannel();
  RegisterAtvvChannel();
  RegisterReceiverChannel();
  RegisterDeepLinkChannel();
  voice::RemoteButtons::Register(GetHandle());
  remote_keys_ = std::make_unique<voice::RemoteKeysDriver>(GetHandle(), kDriverVolumeKeyMessage);

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  HWND hwnd = GetHandle();
  bool maximized = LoadWindowPlacement(hwnd);

  flutter_controller_->engine()->SetNextFrameCallback(
      [this, maximized]() { ::ShowWindow(this->GetHandle(), maximized ? SW_SHOWMAXIMIZED : SW_SHOWNORMAL); });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  // Cancel any pending save timer and save immediately
  if (g_saveTimerId) {
    KillTimer(nullptr, g_saveTimerId);
    g_saveTimerId = 0;
  }
  g_mainHwnd = nullptr;
  // If still fullscreen at shutdown, persist the pre-fullscreen placement
  // rather than the fullscreen rect so the next launch restores correctly.
  if (is_fullscreen_ && placement_before_fullscreen_.length != 0) {
    WriteWindowPlacement(placement_before_fullscreen_);
  } else {
    SaveWindowPlacement(GetHandle());
  }

  window_channel_ = nullptr;
  remote_keys_ = nullptr;  // joins its reader thread
  // Joins the Bluetooth worker before the channel it reports to goes away.
  atvv_remote_ = nullptr;
  atvv_channel_ = nullptr;
  SetVolumeCapture(false);
  receiver_channel_ = nullptr;

  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message, WPARAM const wparam, LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result = flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam, lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case kAtvvEventsMessage:
      DeliverAtvvEvents();
      return 0;
    case WM_INPUT:
      for (const auto& change : remote_buttons_.HandleRawInput(lparam)) HandleRemoteButton(change);
      break;  // DefWindowProc must still see WM_INPUT
    case kDriverVolumeKeyMessage:
      HandleDriverVolumeKey(static_cast<WORD>(wparam), lparam != 0);
      return 0;
    case kVolumeKeyMessage: {
      const char* key = wparam == VK_VOLUME_UP ? "up" : wparam == VK_VOLUME_DOWN ? "down" : "mute";
      SendVolumeKeyToDart(key, lparam != 0, "key");
      return 0;
    }
    case WM_APPCOMMAND: {
      // A TV remote's Home and Search (HID AC Home / AC Search) also arrive as
      // browser commands; left unhandled, Windows passes them on and the shell
      // opens the web browser over Plezy (Adrian, 2026-12-21). Plezy acts on
      // those buttons itself (HandleRemoteButton), so claim the commands here.
      const int command = GET_APPCOMMAND_LPARAM(lparam);
      // Volume as a command (no release): a single step to the receiver while
      // capture is on (PLAN_SHA_100); otherwise Windows' own volume as before.
      if (volume_capture_ && (command == APPCOMMAND_VOLUME_UP || command == APPCOMMAND_VOLUME_DOWN ||
                              command == APPCOMMAND_VOLUME_MUTE)) {
        const char* key = command == APPCOMMAND_VOLUME_UP     ? "up"
                          : command == APPCOMMAND_VOLUME_DOWN ? "down"
                                                              : "mute";
        SendVolumeKeyToDart(key, true, "appcommand");
        return TRUE;
      }
      if (command == APPCOMMAND_BROWSER_HOME || command == APPCOMMAND_BROWSER_SEARCH ||
          command == APPCOMMAND_BROWSER_BACKWARD) {
        return TRUE;
      }
      break;
    }
    case WM_TIMER:
      if (wparam == kRemoteRepeatTimer) {
        if (remote_repeat_vk_ != 0) {
          InjectKey(remote_repeat_vk_, true);
          ::SetTimer(hwnd, kRemoteRepeatTimer, 60, nullptr);
        } else {
          ::KillTimer(hwnd, kRemoteRepeatTimer);
        }
        return 0;
      }
      break;
    case WM_COPYDATA: {
      const auto* data = reinterpret_cast<const COPYDATASTRUCT*>(lparam);
      if (data && data->dwData == kDeepLinkCopyData && data->lpData && data->cbData > 0 && data->cbData < 8192) {
        DeliverDeepLink(std::string(static_cast<const char*>(data->lpData), data->cbData));
        return TRUE;
      }
      break;
    }
    case WM_DISPLAYCHANGE:
      // One bounded, serialized retry for a display that may have reconnected.
      mpv::DisplayModeManager::RecoverIfNeeded();
      break;
    case WM_FONTCHANGE:
      if (flutter_controller_) {
        flutter_controller_->engine()->ReloadSystemFonts();
      }
      break;
    case WM_WINDOWPOSCHANGED:
      // Don't persist placement while fullscreen, mid-toggle, or hidden — the
      // rect would overwrite the user's real window position or show state.
      if (flutter_controller_ && !is_fullscreen_ && !g_suppressPlacementSave && IsWindowVisible(hwnd)) {
        DebounceSaveWindowPlacement(hwnd);
      }
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

// ---------------------------------------------------------------------------
// Native fullscreen (plezy/window method channel)
//
// Works around window_manager 0.5.1's multi-monitor fullscreen bug where the
// window ends up on the wrong monitor and renders only a fragment of the
// Flutter surface. We:
//   1) Resolve the target monitor by the current window's center point
//      (robust across DPI and restore transitions).
//   2) Save WINDOWPLACEMENT + styles once.
//   3) Strip WS_OVERLAPPEDWINDOW and move+size in a single SetWindowPos so
//      Flutter only relayouts once, at the final DPI/size.
//   4) On exit, restore styles and WINDOWPLACEMENT, re-maximizing if needed.
// ---------------------------------------------------------------------------
void FlutterWindow::RegisterWindowChannel() {
  auto messenger = flutter_controller_->engine()->messenger();
  window_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "plezy/window", &flutter::StandardMethodCodec::GetInstance());

  window_channel_->SetMethodCallHandler([this](
                                            const flutter::MethodCall<flutter::EncodableValue>& call,
                                            std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    const std::string& name = call.method_name();
    if (name == "setFullScreen") {
      bool value = false;
      if (const auto* args = std::get_if<flutter::EncodableMap>(call.arguments())) {
        auto it = args->find(flutter::EncodableValue("isFullScreen"));
        if (it != args->end()) {
          if (const bool* b = std::get_if<bool>(&it->second)) value = *b;
        }
      }
      SetNativeFullScreen(value);
      result->Success();
    } else if (name == "isFullScreen") {
      result->Success(flutter::EncodableValue(is_fullscreen_));
    } else {
      result->NotImplemented();
    }
  });
}

// ---------------------------------------------------------------------------
// Google TV remote voice (com.plezy/atvv_remote, PLAN_SHA_94)
//
// The remote's mic uses Google's own Bluetooth voice service, which Windows
// ignores. voice::AtvvRemote holds the link; Dart (lib/services/voice/) runs the
// protocol, decodes the audio and asks a Whisper server for the words.
//   Dart -> native: "start" (look for the remote), "write" (Uint8List command),
//                   "adoptChild" (pid: end that child when Plezy ends)
//   native -> Dart: "onEvent" {kind, data, text, value}
// ---------------------------------------------------------------------------
// Ties a child Plezy started (the speech server, PLAN_SHA_94 option B) to
// Plezy's lifetime: the job object is never closed by hand, so Windows closes
// it when Plezy ends - normally or not - and the job's kill-on-close limit
// ends the child with it.
static bool AdoptChildProcess(DWORD pid) {
  static HANDLE job = nullptr;
  if (!job) {
    job = CreateJobObjectW(nullptr, nullptr);
    if (!job) return false;
    JOBOBJECT_EXTENDED_LIMIT_INFORMATION info{};
    info.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
    if (!SetInformationJobObject(job, JobObjectExtendedLimitInformation, &info, sizeof(info))) {
      CloseHandle(job);
      job = nullptr;
      return false;
    }
  }
  HANDLE process = OpenProcess(PROCESS_SET_QUOTA | PROCESS_TERMINATE, FALSE, pid);
  if (!process) return false;
  const BOOL assigned = AssignProcessToJobObject(job, process);
  CloseHandle(process);
  return assigned != FALSE;
}

void FlutterWindow::RegisterAtvvChannel() {
  auto messenger = flutter_controller_->engine()->messenger();
  atvv_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "com.plezy/atvv_remote", &flutter::StandardMethodCodec::GetInstance());

  atvv_channel_->SetMethodCallHandler([this](
                                          const flutter::MethodCall<flutter::EncodableValue>& call,
                                          std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    const std::string& name = call.method_name();
    if (name == "start") {
      if (!atvv_remote_) atvv_remote_ = std::make_unique<voice::AtvvRemote>(GetHandle(), kAtvvEventsMessage);
      atvv_remote_->Start();
      result->Success(flutter::EncodableValue(true));
    } else if (name == "write") {
      const auto* bytes = std::get_if<std::vector<uint8_t>>(call.arguments());
      if (!bytes || !atvv_remote_) {
        result->Success(flutter::EncodableValue(false));
        return;
      }
      atvv_remote_->Write(*bytes);
      result->Success(flutter::EncodableValue(true));
    } else if (name == "setAway") {
      const auto* away = std::get_if<bool>(call.arguments());
      remote_away_ = away && *away;
      result->Success(flutter::EncodableValue(remote_away_));
    } else if (name == "isAttached") {
      result->Success(flutter::EncodableValue(atvv_remote_ && atvv_remote_->attached()));
    } else if (name == "adoptChild") {
      int64_t pid = 0;
      if (const auto* p32 = std::get_if<int32_t>(call.arguments())) pid = *p32;
      if (const auto* p64 = std::get_if<int64_t>(call.arguments())) pid = *p64;
      result->Success(flutter::EncodableValue(pid > 0 && AdoptChildProcess(static_cast<DWORD>(pid))));
    } else {
      result->NotImplemented();
    }
  });
}

void FlutterWindow::DeliverAtvvEvents() {
  if (!atvv_remote_ || !atvv_channel_) return;
  for (auto& event : atvv_remote_->TakeEvents()) {
    flutter::EncodableMap map{
        {flutter::EncodableValue("kind"), flutter::EncodableValue(event.kind)},
        {flutter::EncodableValue("data"), flutter::EncodableValue(std::move(event.data))},
        {flutter::EncodableValue("text"), flutter::EncodableValue(event.text)},
        {flutter::EncodableValue("value"), flutter::EncodableValue(event.value)},
    };
    atvv_channel_->InvokeMethod("onEvent", std::make_unique<flutter::EncodableValue>(std::move(map)));
  }
}

// Posts a key press or release to the foreground window (Plezy: Raw Input only
// reaches us while Plezy is in front).
static void InjectKey(WORD vk, bool down) {
  INPUT input{};
  input.type = INPUT_KEYBOARD;
  input.ki.wVk = vk;
  input.ki.wScan = static_cast<WORD>(::MapVirtualKeyW(vk, MAPVK_VK_TO_VSC));
  const bool extended = vk == VK_UP || vk == VK_DOWN || vk == VK_LEFT || vk == VK_RIGHT || vk == VK_BROWSER_BACK;
  input.ki.dwFlags = (extended ? KEYEVENTF_EXTENDEDKEY : 0) | (down ? 0 : KEYEVENTF_KEYUP);
  ::SendInput(1, &input, sizeof(INPUT));
}

// TV remote d-pad -> arrow keys / Enter with repeat while held; the other
// buttons go to Dart (PLAN_SHA_94b).
void FlutterWindow::HandleRemoteButton(const voice::RemoteButtonChange& change) {
  if (change.usage == voice::usage::kVolumeUp || change.usage == voice::usage::kVolumeDown ||
      change.usage == voice::usage::kMute) {
    // Windows also makes volume keys of these; Dart drops the twin.
    if (volume_capture_) {
      const char* key = change.usage == voice::usage::kVolumeUp     ? "up"
                        : change.usage == voice::usage::kVolumeDown ? "down"
                                                                    : "mute";
      SendVolumeKeyToDart(key, change.pressed, "hid");
    }
    return;
  }
  WORD vk = 0;
  switch (change.usage) {
    case voice::usage::kMenuUp:
      vk = VK_UP;
      break;
    case voice::usage::kMenuDown:
      vk = VK_DOWN;
      break;
    case voice::usage::kMenuLeft:
      vk = VK_LEFT;
      break;
    case voice::usage::kMenuRight:
      vk = VK_RIGHT;
      break;
    case voice::usage::kMenuPick:
      vk = VK_RETURN;
      break;
    case voice::usage::kAcBack:
      // A "back" key, not Escape: on a computer Plezy uses Escape to leave
      // fullscreen, which showed the window frame (Adrian, 2026-12-21).
      vk = VK_BROWSER_BACK;
      break;
    default:
      break;
  }
  HWND hwnd = GetHandle();
  if (vk != 0) {
    if (remote_away_) return;
    if (change.pressed) {
      InjectKey(vk, true);
      // Only the arrows repeat while held. A repeated Back reads as a second
      // press, and Plezy's home screen exits on Back twice (Adrian, 2026-12-21).
      const bool repeats = vk == VK_UP || vk == VK_DOWN || vk == VK_LEFT || vk == VK_RIGHT;
      if (repeats) {
        remote_repeat_vk_ = vk;
        ::SetTimer(hwnd, kRemoteRepeatTimer, 400, nullptr);
      }
    } else {
      if (remote_repeat_vk_ == vk) {
        remote_repeat_vk_ = 0;
        ::KillTimer(hwnd, kRemoteRepeatTimer);
      }
      InjectKey(vk, false);
    }
    return;
  }
  if (change.pressed && change.usage != voice::usage::kAcBack) SendRemoteButtonToDart(change.usage);
}

void FlutterWindow::SendRemoteButtonToDart(uint16_t usage) {
  if (!atvv_channel_) return;
  flutter::EncodableMap map{
      {flutter::EncodableValue("kind"), flutter::EncodableValue("button")},
      {flutter::EncodableValue("data"), flutter::EncodableValue(std::vector<uint8_t>{})},
      {flutter::EncodableValue("text"), flutter::EncodableValue("")},
      {flutter::EncodableValue("value"), flutter::EncodableValue(static_cast<int64_t>(usage))},
  };
  atvv_channel_->InvokeMethod("onEvent", std::make_unique<flutter::EncodableValue>(std::move(map)));
}

// ---------------------------------------------------------------------------
// Receiver volume (com.plezy/receiver_volume, PLAN_SHA_100)
//
// Dart -> native: "setCapture" (bool) - catch Volume +/-/Mute before Windows
//                 acts on them; answers whether the hook is in place.
// native -> Dart: "onVolumeKey" {key: up|down|mute, pressed, source:
//                 key|appcommand|hid}
//
// A low-level keyboard hook sees the volume keys from every keyboard and
// remote, whichever window is in front (the SHIELD may have the screen), and
// swallowing them there keeps Windows' volume and its pop-up still. It only
// posts a message, so it never holds up typing.
// ---------------------------------------------------------------------------
static HHOOK g_volumeHook = nullptr;
static HWND g_volumeHwnd = nullptr;

static LRESULT CALLBACK VolumeKeyHookProc(int code, WPARAM wparam, LPARAM lparam) {
  if (code == HC_ACTION && g_volumeHwnd) {
    const auto* info = reinterpret_cast<const KBDLLHOOKSTRUCT*>(lparam);
    const DWORD vk = info->vkCode;
    if ((vk == VK_VOLUME_UP || vk == VK_VOLUME_DOWN || vk == VK_VOLUME_MUTE) && !(info->flags & LLKHF_INJECTED)) {
      const bool down = wparam == WM_KEYDOWN || wparam == WM_SYSKEYDOWN;
      ::PostMessageW(g_volumeHwnd, kVolumeKeyMessage, vk, down ? 1 : 0);
      return 1;
    }
  }
  return ::CallNextHookEx(g_volumeHook, code, wparam, lparam);
}

// Windows' own volume, for the kiosk (PLAN_SHA_100 Amendment 1): with no
// Explorer shell nothing turns the volume keys into a volume change, so Plezy
// does it on the default speakers. Returns {volume: 0-100, muted} or null.
static flutter::EncodableValue AdjustSystemVolume(const std::string& action) {
  using Microsoft::WRL::ComPtr;
  ComPtr<IMMDeviceEnumerator> enumerator;
  if (FAILED(::CoCreateInstance(__uuidof(MMDeviceEnumerator), nullptr, CLSCTX_ALL, IID_PPV_ARGS(&enumerator)))) {
    return flutter::EncodableValue();
  }
  ComPtr<IMMDevice> device;
  if (FAILED(enumerator->GetDefaultAudioEndpoint(eRender, eConsole, &device))) return flutter::EncodableValue();
  ComPtr<IAudioEndpointVolume> endpoint;
  if (FAILED(device->Activate(__uuidof(IAudioEndpointVolume), CLSCTX_ALL, nullptr,
                              reinterpret_cast<void**>(endpoint.GetAddressOf())))) {
    return flutter::EncodableValue();
  }
  float level = 0;
  BOOL muted = FALSE;
  endpoint->GetMasterVolumeLevelScalar(&level);
  endpoint->GetMute(&muted);
  constexpr float kStep = 0.02f;
  if (action == "up" || action == "down") {
    float next = level + (action == "up" ? kStep : -kStep);
    next = std::clamp(std::round(next * 50.0f) / 50.0f, 0.0f, 1.0f);
    endpoint->SetMasterVolumeLevelScalar(next, nullptr);
    // Turning the volume up unmutes, as Windows' own keys do.
    if (action == "up" && muted) {
      endpoint->SetMute(FALSE, nullptr);
      muted = FALSE;
    }
    level = next;
  } else if (action == "mute") {
    muted = !muted;
    endpoint->SetMute(muted, nullptr);
  } else if (action.rfind("set:", 0) == 0) {
    // The settings slider / start-up restore: an absolute level, 0-100.
    int percent = std::atoi(action.c_str() + 4);
    percent = std::clamp(percent, 0, 100);
    level = static_cast<float>(percent) / 100.0f;
    endpoint->SetMasterVolumeLevelScalar(level, nullptr);
    if (percent > 0 && muted) {
      endpoint->SetMute(FALSE, nullptr);
      muted = FALSE;
    }
  }
  return flutter::EncodableValue(flutter::EncodableMap{
      {flutter::EncodableValue("volume"), flutter::EncodableValue(static_cast<int64_t>(std::lround(level * 100)))},
      {flutter::EncodableValue("muted"), flutter::EncodableValue(muted != FALSE)},
  });
}

bool FlutterWindow::SetVolumeCapture(bool capture) {
  if (capture && !g_volumeHook) {
    g_volumeHwnd = GetHandle();
    g_volumeHook = ::SetWindowsHookExW(WH_KEYBOARD_LL, VolumeKeyHookProc, ::GetModuleHandleW(nullptr), 0);
  } else if (!capture && g_volumeHook) {
    ::UnhookWindowsHookEx(g_volumeHook);
    g_volumeHook = nullptr;
    g_volumeHwnd = nullptr;
  }
  volume_capture_ = capture;
  return !capture || g_volumeHook != nullptr;
}

void FlutterWindow::RegisterReceiverChannel() {
  auto messenger = flutter_controller_->engine()->messenger();
  receiver_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "com.plezy/receiver_volume", &flutter::StandardMethodCodec::GetInstance());

  receiver_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name() == "setCapture") {
          const auto* capture = std::get_if<bool>(call.arguments());
          result->Success(flutter::EncodableValue(SetVolumeCapture(capture && *capture)));
        } else if (call.method_name() == "shellRunning") {
          // Explorer's taskbar window: there when the normal desktop runs.
          result->Success(flutter::EncodableValue(::FindWindowW(L"Shell_TrayWnd", nullptr) != nullptr));
        } else if (call.method_name() == "systemVolume") {
          const auto* action = std::get_if<std::string>(call.arguments());
          result->Success(AdjustSystemVolume(action ? *action : std::string("get")));
        } else {
          result->NotImplemented();
        }
      });
}

// Windows never makes volume keys of these (keyboard-page 0x80/0x81), so with
// capture off (a desktop running, no receiver) Plezy hands them to Windows as
// real volume keys; with capture on, Dart routes them (Onkyo / film / Windows).
void FlutterWindow::HandleDriverVolumeKey(WORD vk, bool pressed) {
  if (volume_capture_) {
    SendVolumeKeyToDart(vk == VK_VOLUME_UP ? "up" : "down", pressed, "hid");
  } else {
    InjectKey(vk, pressed);
  }
}

void FlutterWindow::SendVolumeKeyToDart(const char* key, bool pressed, const char* source) {
  if (!receiver_channel_) return;
  flutter::EncodableMap map{
      {flutter::EncodableValue("key"), flutter::EncodableValue(key)},
      {flutter::EncodableValue("pressed"), flutter::EncodableValue(pressed)},
      {flutter::EncodableValue("source"), flutter::EncodableValue(source)},
  };
  receiver_channel_->InvokeMethod("onVolumeKey", std::make_unique<flutter::EncodableValue>(std::move(map)));
}

void FlutterWindow::RegisterDeepLinkChannel() {
  auto messenger = flutter_controller_->engine()->messenger();
  deep_link_channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "com.plezy/deep_link", &flutter::StandardMethodCodec::GetInstance());

  deep_link_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        if (call.method_name() == "takeInitialLink") {
          deep_link_ready_ = true;
          std::string link = std::move(pending_deep_link_);
          pending_deep_link_.clear();
          result->Success(link.empty() ? flutter::EncodableValue() : flutter::EncodableValue(link));
        } else {
          result->NotImplemented();
        }
      });
}

void FlutterWindow::DeliverDeepLink(std::string link) {
  if (deep_link_ready_ && deep_link_channel_) {
    deep_link_channel_->InvokeMethod("onLink", std::make_unique<flutter::EncodableValue>(std::move(link)));
  } else {
    pending_deep_link_ = std::move(link);
  }
}

void FlutterWindow::NotifyFullScreenChanged() {
  if (!window_channel_) return;
  window_channel_->InvokeMethod("onFullScreenChanged", std::make_unique<flutter::EncodableValue>(is_fullscreen_));
}

void FlutterWindow::SetNativeFullScreen(bool fullscreen) {
  HWND hwnd = GetHandle();
  if (!hwnd) return;
  if (fullscreen == is_fullscreen_) return;

  g_suppressPlacementSave = true;
  // Also cancel any pending save so a WM_WINDOWPOSCHANGED just before the
  // toggle doesn't fire SaveTimerProc mid-transition.
  if (g_saveTimerId) {
    KillTimer(nullptr, g_saveTimerId);
    g_saveTimerId = 0;
  }

  if (fullscreen) {
    // Resolve target monitor first — if this fails we bail before mutating
    // any saved state, so a subsequent exit call has nothing stale to act on.
    RECT wr{};
    ::GetWindowRect(hwnd, &wr);
    // Center point is stable across maximize/straddle cases where
    // MonitorFromWindow would resolve to the neighbor monitor.
    POINT center{(wr.left + wr.right) / 2, (wr.top + wr.bottom) / 2};
    MONITORINFO mi{};
    mi.cbSize = sizeof(mi);
    if (!::GetMonitorInfoW(::MonitorFromPoint(center, MONITOR_DEFAULTTONEAREST), &mi)) {
      g_suppressPlacementSave = false;
      return;
    }

    // Save pre-fullscreen state (showCmd inside the placement carries the
    // maximize bit, so no separate flag is needed).
    QueryWindowPlacement(hwnd, &placement_before_fullscreen_);
    style_before_fullscreen_ = ::GetWindowLongPtr(hwnd, GWL_STYLE);
    ex_style_before_fullscreen_ = ::GetWindowLongPtr(hwnd, GWL_EXSTYLE);

    // Strip frame/caption. Stripping WS_OVERLAPPEDWINDOW alone is enough to
    // make the following SetWindowPos use the given rect exactly — no need
    // to ShowWindow(SW_SHOWNORMAL) first (would cause a second relayout).
    ::SetWindowLongPtr(hwnd, GWL_STYLE, style_before_fullscreen_ & ~WS_OVERLAPPEDWINDOW);
    ::SetWindowLongPtr(
        hwnd, GWL_EXSTYLE,
        ex_style_before_fullscreen_ & ~(WS_EX_DLGMODALFRAME | WS_EX_WINDOWEDGE | WS_EX_CLIENTEDGE | WS_EX_STATICEDGE));

    const RECT& r = mi.rcMonitor;
    ::SetWindowPos(
        hwnd, HWND_TOP, r.left, r.top, r.right - r.left, r.bottom - r.top,
        SWP_FRAMECHANGED | SWP_NOZORDER | SWP_NOACTIVATE);

    is_fullscreen_ = true;
  } else {
    if (style_before_fullscreen_ != 0) {
      ::SetWindowLongPtr(hwnd, GWL_STYLE, style_before_fullscreen_);
      ::SetWindowLongPtr(hwnd, GWL_EXSTYLE, ex_style_before_fullscreen_);
    }

    if (placement_before_fullscreen_.length == sizeof(WINDOWPLACEMENT)) {
      WINDOWPLACEMENT wp = placement_before_fullscreen_;
      if (wp.showCmd == SW_SHOWMINIMIZED) wp.showCmd = SW_SHOWNORMAL;
      ::SetWindowPlacement(hwnd, &wp);
    }

    // Force a frame refresh so restored chrome paints.
    ::SetWindowPos(
        hwnd, nullptr, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED);

    is_fullscreen_ = false;
    placement_before_fullscreen_ = {};
    style_before_fullscreen_ = 0;
    ex_style_before_fullscreen_ = 0;
  }

  g_suppressPlacementSave = false;
  NotifyFullScreenChanged();
}
