#include "voice/remote_buttons.h"

#include <hidusage.h>
#include <hidpi.h>

namespace voice {

namespace {
constexpr USAGE kConsumerPage = 0x0C;
constexpr USAGE kConsumerControl = 0x01;
}  // namespace

bool RemoteButtons::Register(HWND hwnd) {
  RAWINPUTDEVICE device{};
  device.usUsagePage = kConsumerPage;
  device.usUsage = kConsumerControl;
  device.dwFlags = 0;  // foreground only
  device.hwndTarget = hwnd;
  return ::RegisterRawInputDevices(&device, 1, sizeof(device)) != FALSE;
}

RemoteButtons::Device* RemoteButtons::DeviceFor(HANDLE handle) {
  auto found = devices_.find(handle);
  if (found != devices_.end()) return &found->second;

  Device device;
  UINT size = 0;
  if (::GetRawInputDeviceInfoW(handle, RIDI_PREPARSEDDATA, nullptr, &size) == 0 && size > 0) {
    device.preparsed.resize(size);
    if (::GetRawInputDeviceInfoW(handle, RIDI_PREPARSEDDATA, device.preparsed.data(), &size) == static_cast<UINT>(-1)) {
      device.preparsed.clear();
    }
  }
  if (!device.preparsed.empty()) {
    auto* preparsed = reinterpret_cast<PHIDP_PREPARSED_DATA>(device.preparsed.data());
    HIDP_CAPS caps{};
    if (HidP_GetCaps(preparsed, &caps) == HIDP_STATUS_SUCCESS && caps.NumberInputButtonCaps > 0) {
      std::vector<HIDP_BUTTON_CAPS> buttons(caps.NumberInputButtonCaps);
      USHORT count = caps.NumberInputButtonCaps;
      if (HidP_GetButtonCaps(HidP_Input, buttons.data(), &count, preparsed) == HIDP_STATUS_SUCCESS) {
        for (USHORT i = 0; i < count; ++i) {
          const auto& cap = buttons[i];
          if (cap.UsagePage != kConsumerPage) continue;
          const bool has_menu_up = cap.IsRange
                                       ? (cap.Range.UsageMin <= usage::kMenuUp && usage::kMenuUp <= cap.Range.UsageMax)
                                       : cap.NotRange.Usage == usage::kMenuUp;
          if (has_menu_up) device.is_tv_remote = true;
        }
      }
    }
  }
  return &devices_.emplace(handle, std::move(device)).first->second;
}

std::vector<RemoteButtonChange> RemoteButtons::HandleRawInput(LPARAM lparam) {
  std::vector<RemoteButtonChange> changes;
  UINT size = 0;
  auto raw_handle = reinterpret_cast<HRAWINPUT>(lparam);
  if (::GetRawInputData(raw_handle, RID_INPUT, nullptr, &size, sizeof(RAWINPUTHEADER)) != 0 || size == 0) {
    return changes;
  }
  std::vector<uint8_t> buffer(size);
  if (::GetRawInputData(raw_handle, RID_INPUT, buffer.data(), &size, sizeof(RAWINPUTHEADER)) != size) return changes;
  const auto* raw = reinterpret_cast<const RAWINPUT*>(buffer.data());
  if (raw->header.dwType != RIM_TYPEHID) return changes;

  Device* device = DeviceFor(raw->header.hDevice);
  if (!device || !device->is_tv_remote) return changes;
  auto* preparsed = reinterpret_cast<PHIDP_PREPARSED_DATA>(device->preparsed.data());

  const DWORD report_size = raw->data.hid.dwSizeHid;
  for (DWORD r = 0; r < raw->data.hid.dwCount; ++r) {
    auto* report = const_cast<PCHAR>(reinterpret_cast<const char*>(raw->data.hid.bRawData + r * report_size));
    USAGE usages[16];
    ULONG length = 16;
    if (HidP_GetUsages(HidP_Input, kConsumerPage, 0, usages, &length, preparsed, report, report_size) !=
        HIDP_STATUS_SUCCESS) {
      continue;
    }
    std::set<uint16_t> now(usages, usages + length);
    for (uint16_t u : now) {
      if (!device->down.count(u)) changes.push_back({u, true});
    }
    for (uint16_t u : device->down) {
      if (!now.count(u)) changes.push_back({u, false});
    }
    device->down = std::move(now);
  }
  return changes;
}

}  // namespace voice
