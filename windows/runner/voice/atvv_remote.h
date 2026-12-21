#ifndef RUNNER_VOICE_ATVV_REMOTE_H_
#define RUNNER_VOICE_ATVV_REMOTE_H_

#include <windows.h>

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

namespace voice {

// One thing that happened on the remote link, for Dart.
//   kind "ctl"        data = a control notification (AB5E0004)
//   kind "rx"         data = an audio notification (AB5E0003)
//   kind "attached"   text = the remote's name
//   kind "subscribed" value = 1 when both notifications are on, 0 when that failed
//   kind "conn"       value = 1 connected, 0 disconnected
//   kind "log"        text = a line for Plezy's log
struct AtvvEvent {
  std::string kind;
  std::vector<uint8_t> data;
  std::string text;
  int64_t value = 0;
};

// Bluetooth link to a paired TV remote that has Google's voice service (ATVV,
// "Google Voice over BLE"), such as the Google TV Streamer remote. Windows keeps
// the remote's buttons as a keyboard; the voice service stays open to apps.
//
// Deliberately thin: it finds the remote, turns on its control and audio
// notifications and writes the commands Dart asks for. The protocol, the audio
// decoding and speech-to-text live in Dart (lib/services/voice/), where they
// can be unit tested without Bluetooth.
//
// WinRT calls block, so they run on a worker thread. Notifications arrive on
// WinRT threads; they are queued and the owner is woken with
// PostMessage(notify_hwnd, notify_message) to collect them on the platform
// thread with TakeEvents().
class AtvvRemote {
 public:
  AtvvRemote(HWND notify_hwnd, UINT notify_message);
  ~AtvvRemote();

  AtvvRemote(const AtvvRemote&) = delete;
  AtvvRemote& operator=(const AtvvRemote&) = delete;

  // Starts looking for the remote (idempotent).
  void Start();

  // Queues a command for the remote's command characteristic (AB5E0002).
  void Write(std::vector<uint8_t> bytes);

  // Everything queued since the last call, oldest first.
  std::vector<AtvvEvent> TakeEvents();

  bool attached() const;

 private:
  struct Impl;
  std::unique_ptr<Impl> impl_;
};

}  // namespace voice

#endif  // RUNNER_VOICE_ATVV_REMOTE_H_
