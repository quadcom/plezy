#include "voice/remote_keys_driver.h"

#include <hidusage.h>
#include <hidpi.h>
#include <hidsdi.h>
#include <setupapi.h>

#include <algorithm>
#include <cwctype>
#include <string>
#include <vector>

namespace voice {

namespace {

constexpr wchar_t kDevicePath[] = L"\\\\.\\PlezyRemoteKeys";
constexpr DWORD kIoctlNextReport = CTL_CODE(FILE_DEVICE_UNKNOWN, 0x800, METHOD_BUFFERED, FILE_READ_ACCESS);
constexpr USAGE kKeyboardPage = 0x07;
constexpr USAGE kVolumeUp = 0x80;
constexpr USAGE kVolumeDown = 0x81;

// Must match REPORT in local/theater-pc/remotekeys-driver/plezyremotekeys.c.
struct DriverReport {
  ULONG sequence;
  ULONG length;
  UCHAR data[16];
};

std::wstring Lower(std::wstring s) {
  std::transform(s.begin(), s.end(), s.begin(), [](wchar_t c) { return static_cast<wchar_t>(std::towlower(c)); });
  return s;
}

// The report descriptor of the remote's keyboard collection (COL01). Opening it
// with no access is allowed even though Windows owns keyboards.
// Caller frees with HidD_FreePreparsedData.
PHIDP_PREPARSED_DATA LoadPreparsed() {
  GUID hid;
  HidD_GetHidGuid(&hid);
  PHIDP_PREPARSED_DATA result = nullptr;
  HDEVINFO set = SetupDiGetClassDevsW(&hid, nullptr, nullptr, DIGCF_PRESENT | DIGCF_DEVICEINTERFACE);
  if (set == INVALID_HANDLE_VALUE) return result;
  SP_DEVICE_INTERFACE_DATA iface{sizeof(iface)};
  for (DWORD i = 0; !result && SetupDiEnumDeviceInterfaces(set, nullptr, &hid, i, &iface); ++i) {
    DWORD size = 0;
    SetupDiGetDeviceInterfaceDetailW(set, &iface, nullptr, 0, &size, nullptr);
    if (size == 0) continue;
    std::vector<uint8_t> buffer(size);
    auto* detail = reinterpret_cast<SP_DEVICE_INTERFACE_DETAIL_DATA_W*>(buffer.data());
    detail->cbSize = sizeof(SP_DEVICE_INTERFACE_DETAIL_DATA_W);
    if (!SetupDiGetDeviceInterfaceDetailW(set, &iface, detail, size, nullptr, nullptr)) continue;
    const std::wstring path = Lower(detail->DevicePath);
    if (path.find(L"vid&0118d1_pid&9451") == std::wstring::npos || path.find(L"col01") == std::wstring::npos) continue;
    HANDLE h = CreateFileW(detail->DevicePath, 0, FILE_SHARE_READ | FILE_SHARE_WRITE, nullptr, OPEN_EXISTING, 0, nullptr);
    if (h == INVALID_HANDLE_VALUE) continue;
    PHIDP_PREPARSED_DATA pre = nullptr;
    if (HidD_GetPreparsedData(h, &pre)) {
      HIDP_CAPS caps;
      if (HidP_GetCaps(pre, &caps) == HIDP_STATUS_SUCCESS && caps.UsagePage == 0x01 && caps.Usage == 0x06) {
        result = pre;
      } else {
        HidD_FreePreparsedData(pre);
      }
    }
    CloseHandle(h);
  }
  SetupDiDestroyDeviceInfoList(set);
  return result;
}

// Which volume keys are down in |report|. Falls back to "report 1, bit 0 = up,
// bit 1 = down" when the descriptor isn't available.
void Decode(PHIDP_PREPARSED_DATA pre, const DriverReport& report, bool* up, bool* down) {
  *up = *down = false;
  if (report.length == 0) return;
  if (pre) {
    USAGE usages[8];
    ULONG count = 8;
    std::vector<uint8_t> data(report.data, report.data + report.length);
    HIDP_CAPS caps;
    if (HidP_GetCaps(pre, &caps) == HIDP_STATUS_SUCCESS && caps.InputReportByteLength > data.size()) {
      data.resize(caps.InputReportByteLength, 0);
    }
    if (HidP_GetUsages(HidP_Input, kKeyboardPage, 0, usages, &count, pre, reinterpret_cast<PCHAR>(data.data()),
                       static_cast<ULONG>(data.size())) == HIDP_STATUS_SUCCESS) {
      for (ULONG i = 0; i < count; ++i) {
        if (usages[i] == kVolumeUp) *up = true;
        if (usages[i] == kVolumeDown) *down = true;
      }
      return;
    }
  }
  if (report.length >= 2 && report.data[0] == 0x01) {
    *up = (report.data[1] & 0x01) != 0;
    *down = (report.data[1] & 0x02) != 0;
  }
}

}  // namespace

RemoteKeysDriver::RemoteKeysDriver(HWND hwnd, UINT message) : hwnd_(hwnd), message_(message) {
  wake_ = CreateEventW(nullptr, TRUE, FALSE, nullptr);
  thread_ = std::thread([this] { Run(); });
}

RemoteKeysDriver::~RemoteKeysDriver() {
  stop_ = true;
  if (wake_) SetEvent(wake_);
  HANDLE h = device_.load();
  if (h != INVALID_HANDLE_VALUE) CancelIoEx(h, nullptr);
  if (thread_.joinable()) thread_.join();
  if (wake_) CloseHandle(wake_);
}

void RemoteKeysDriver::Run() {
  bool up_down = false, down_down = false;
  while (!stop_) {
    HANDLE h = CreateFileW(kDevicePath, GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE, nullptr, OPEN_EXISTING, 0,
                           nullptr);
    if (h == INVALID_HANDLE_VALUE) {
      WaitForSingleObject(wake_, 15000);
      continue;
    }
    device_ = h;
    PHIDP_PREPARSED_DATA preparsed = LoadPreparsed();
    while (!stop_) {
      DriverReport report{};
      DWORD got = 0;
      if (!DeviceIoControl(h, kIoctlNextReport, nullptr, 0, &report, sizeof(report), &got, nullptr) ||
          got < sizeof(report)) {
        break;  // cancelled, remote gone (control device deleted) or the driver unloaded
      }
      if (!preparsed) preparsed = LoadPreparsed();
      bool up = false, down = false;
      Decode(preparsed, report, &up, &down);
      if (up != up_down) PostMessageW(hwnd_, message_, VK_VOLUME_UP, up ? 1 : 0);
      if (down != down_down) PostMessageW(hwnd_, message_, VK_VOLUME_DOWN, down ? 1 : 0);
      up_down = up;
      down_down = down;
    }
    device_ = INVALID_HANDLE_VALUE;
    CloseHandle(h);
    if (preparsed) HidD_FreePreparsedData(preparsed);
    if (up_down) PostMessageW(hwnd_, message_, VK_VOLUME_UP, 0);
    if (down_down) PostMessageW(hwnd_, message_, VK_VOLUME_DOWN, 0);
    up_down = down_down = false;
    if (!stop_) WaitForSingleObject(wake_, 2000);
  }
}

}  // namespace voice
