#ifndef RUNNER_VOICE_REMOTE_BUTTONS_H_
#define RUNNER_VOICE_REMOTE_BUTTONS_H_

#include <windows.h>

#include <cstdint>
#include <map>
#include <set>
#include <vector>

namespace voice {

// HID consumer-page usages a TV remote sends (Google TV Streamer remote,
// read from its report descriptor 2026-12-21).
namespace usage {
constexpr uint16_t kMenuPick = 0x41;
constexpr uint16_t kMenuUp = 0x42;
constexpr uint16_t kMenuDown = 0x43;
constexpr uint16_t kMenuLeft = 0x44;
constexpr uint16_t kMenuRight = 0x45;
constexpr uint16_t kAcSearch = 0x221;
constexpr uint16_t kAcHome = 0x223;
constexpr uint16_t kAcBack = 0x224;
// Volume (PLAN_SHA_100): only seen when the remote sends volume to the PC
// rather than by IR; Windows also turns these into volume keys.
constexpr uint16_t kMute = 0xE2;
constexpr uint16_t kVolumeUp = 0xE9;
constexpr uint16_t kVolumeDown = 0xEA;
}  // namespace usage

struct RemoteButtonChange {
  uint16_t usage;
  bool pressed;
};

// Reads TV-remote buttons from the HID consumer-control collection through
// Raw Input (PLAN_SHA_94b). Windows has no keys for the remote's d-pad (HID
// "Menu Up/Down/Left/Right/Pick"), so Plezy reads them itself.
//
// Only devices whose consumer collection declares Menu Up count as TV
// remotes; a keyboard's media keys are left to Windows. Registered without
// RIDEV_INPUTSINK, so reports arrive only while Plezy is the foreground app.
class RemoteButtons {
 public:
  // Registers for consumer-control raw input on |hwnd|.
  static bool Register(HWND hwnd);

  // Turns one WM_INPUT into button presses and releases (empty when it isn't
  // from a TV remote).
  std::vector<RemoteButtonChange> HandleRawInput(LPARAM lparam);

 private:
  struct Device {
    std::vector<uint8_t> preparsed;
    bool is_tv_remote = false;
    std::set<uint16_t> down;
  };

  Device* DeviceFor(HANDLE handle);

  std::map<HANDLE, Device> devices_;
};

}  // namespace voice

#endif  // RUNNER_VOICE_REMOTE_BUTTONS_H_
