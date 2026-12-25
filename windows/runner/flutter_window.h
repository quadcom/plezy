#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>

#include "voice/atvv_remote.h"
#include "voice/remote_buttons.h"
#include "voice/remote_keys_driver.h"
#include "win32_window.h"

class FlutterWindow : public Win32Window {
 public:
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

  // WM_COPYDATA tag a second Plezy uses to hand its plezy:// link to this one
  // (PLAN_SHA_98 pick #22).
  static constexpr ULONG_PTR kDeepLinkCopyData = 0x504C5A59;  // 'PLZY'

  // The plezy:// link Plezy was started with, kept until Dart asks for it.
  void SetInitialDeepLink(std::string link) { pending_deep_link_ = std::move(link); }

 protected:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam, LPARAM const lparam) noexcept override;

 private:
  flutter::DartProject project_;

  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> window_channel_;

  // Fullscreen state tracking for monitor-aware native fullscreen.
  // Maximize state lives inside `placement_before_fullscreen_.showCmd`.
  bool is_fullscreen_ = false;
  WINDOWPLACEMENT placement_before_fullscreen_{};
  LONG_PTR style_before_fullscreen_ = 0;
  LONG_PTR ex_style_before_fullscreen_ = 0;

  void RegisterWindowChannel();
  void SetNativeFullScreen(bool fullscreen);
  void NotifyFullScreenChanged();

  // Google TV (ATVV) remote voice link, "com.plezy/atvv_remote" (PLAN_SHA_94).
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> atvv_channel_;
  std::unique_ptr<voice::AtvvRemote> atvv_remote_;
  void RegisterAtvvChannel();
  void DeliverAtvvEvents();

  // TV remote buttons read through Raw Input (PLAN_SHA_94b).
  voice::RemoteButtons remote_buttons_;
  WORD remote_repeat_vk_ = 0;
  // While another source (the SHIELD) is on screen, the d-pad must not move
  // Plezy's focus unseen; set from Dart ("setAway").
  bool remote_away_ = false;
  void HandleRemoteButton(const voice::RemoteButtonChange& change);
  void SendRemoteButtonToDart(uint16_t usage);

  // Volume +/-/Mute -> an Onkyo receiver over the network, handled in Dart
  // (PLAN_SHA_100, "com.plezy/receiver_volume"). While capture is on the
  // volume keys are caught before Windows changes its own volume.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> receiver_channel_;
  bool volume_capture_ = false;
  void RegisterReceiverChannel();
  bool SetVolumeCapture(bool capture);
  void SendVolumeKeyToDart(const char* key, bool pressed, const char* source);
  // Volume Up/Down from the remote through Plezy's filter driver (PLAN_SHA_107).
  std::unique_ptr<voice::RemoteKeysDriver> remote_keys_;
  void HandleDriverVolumeKey(WORD vk, bool pressed);

  // plezy:// links (PLAN_SHA_98 pick #22), "com.plezy/deep_link". A link that
  // arrives before Dart has asked for the start link waits in
  // pending_deep_link_ (latest wins).
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> deep_link_channel_;
  std::string pending_deep_link_;
  bool deep_link_ready_ = false;
  void RegisterDeepLinkChannel();
  void DeliverDeepLink(std::string link);
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
