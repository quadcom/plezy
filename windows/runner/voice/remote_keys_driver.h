#ifndef RUNNER_VOICE_REMOTE_KEYS_DRIVER_H_
#define RUNNER_VOICE_REMOTE_KEYS_DRIVER_H_

#include <windows.h>

#include <atomic>
#include <thread>

namespace voice {

// Volume Up/Down from the Google TV remote through Plezy's own filter driver
// (PLAN_SHA_107). The remote sends volume as keyboard-page usages 0x80/0x81,
// which Windows' keyboard driver drops; the PlezyRemoteKeys filter copies each
// report of the remote's keyboard collection to \\.\PlezyRemoteKeys. This
// worker reads them, decodes them with that collection's report descriptor and
// posts |message| to |hwnd|: wparam = VK_VOLUME_UP / VK_VOLUME_DOWN,
// lparam = 1 pressed / 0 released. Does nothing when the driver is absent
// (checks again every 15 s).
class RemoteKeysDriver {
 public:
  RemoteKeysDriver(HWND hwnd, UINT message);
  ~RemoteKeysDriver();
  RemoteKeysDriver(const RemoteKeysDriver&) = delete;
  RemoteKeysDriver& operator=(const RemoteKeysDriver&) = delete;

 private:
  void Run();

  HWND hwnd_;
  UINT message_;
  std::atomic<bool> stop_{false};
  std::atomic<HANDLE> device_{INVALID_HANDLE_VALUE};
  HANDLE wake_ = nullptr;
  std::thread thread_;
};

}  // namespace voice

#endif  // RUNNER_VOICE_REMOTE_KEYS_DRIVER_H_
