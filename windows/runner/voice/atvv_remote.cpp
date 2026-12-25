#include "voice/atvv_remote.h"

#include <winrt/Windows.Devices.Bluetooth.GenericAttributeProfile.h>
#include <winrt/Windows.Devices.Bluetooth.h>
#include <winrt/Windows.Devices.Enumeration.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Storage.Streams.h>

#include <atomic>
#include <chrono>
#include <condition_variable>
#include <deque>
#include <mutex>
#include <thread>

namespace voice {

namespace {

using winrt::Windows::Devices::Bluetooth::BluetoothCacheMode;
using winrt::Windows::Devices::Bluetooth::BluetoothConnectionStatus;
using winrt::Windows::Devices::Bluetooth::BluetoothLEDevice;
using winrt::Windows::Devices::Bluetooth::GenericAttributeProfile::GattCharacteristic;
using winrt::Windows::Devices::Bluetooth::GenericAttributeProfile::GattClientCharacteristicConfigurationDescriptorValue;
using winrt::Windows::Devices::Bluetooth::GenericAttributeProfile::GattCommunicationStatus;
using winrt::Windows::Devices::Bluetooth::GenericAttributeProfile::GattDeviceService;
using winrt::Windows::Devices::Bluetooth::GenericAttributeProfile::GattValueChangedEventArgs;
using winrt::Windows::Devices::Bluetooth::GenericAttributeProfile::GattWriteOption;
using winrt::Windows::Devices::Enumeration::DeviceInformation;
using winrt::Windows::Storage::Streams::DataReader;
using winrt::Windows::Storage::Streams::DataWriter;
using winrt::Windows::Storage::Streams::IBuffer;

// Google Voice over BLE (ATVV) service and characteristics.
constexpr winrt::guid kService{0xab5e0001, 0x5a21, 0x4f05, {0xbc, 0x7d, 0xaf, 0x01, 0xf6, 0x17, 0xb6, 0x64}};
constexpr winrt::guid kTx{0xab5e0002, 0x5a21, 0x4f05, {0xbc, 0x7d, 0xaf, 0x01, 0xf6, 0x17, 0xb6, 0x64}};
constexpr winrt::guid kRx{0xab5e0003, 0x5a21, 0x4f05, {0xbc, 0x7d, 0xaf, 0x01, 0xf6, 0x17, 0xb6, 0x64}};
constexpr winrt::guid kCtl{0xab5e0004, 0x5a21, 0x4f05, {0xbc, 0x7d, 0xaf, 0x01, 0xf6, 0x17, 0xb6, 0x64}};

// Google's remote-setup service: D343BFC1 opens/closes an IR-programming
// session (01 / 00), D343BFC2 + D343BFC3 add one key's IR code. Found from a
// Google TV's Bluetooth log, 2026-12-24 (PLAN_SHA_107).
constexpr winrt::guid kSetupService{0xd343bfc0, 0x5a21, 0x4f05, {0xbc, 0x7d, 0xaf, 0x01, 0xf6, 0x17, 0xb6, 0x64}};
constexpr winrt::guid kSetupSession{0xd343bfc1, 0x5a21, 0x4f05, {0xbc, 0x7d, 0xaf, 0x01, 0xf6, 0x17, 0xb6, 0x64}};

constexpr auto kTick = std::chrono::seconds(2);
constexpr auto kAttachRetry = std::chrono::seconds(15);
constexpr auto kSubscribeRetry = std::chrono::seconds(10);

std::vector<uint8_t> ToBytes(const IBuffer& buffer) {
  auto reader = DataReader::FromBuffer(buffer);
  std::vector<uint8_t> bytes(reader.UnconsumedBufferLength());
  if (!bytes.empty()) reader.ReadBytes(bytes);
  return bytes;
}

IBuffer ToBuffer(const std::vector<uint8_t>& bytes) {
  DataWriter writer;
  writer.WriteBytes(winrt::array_view<const uint8_t>(bytes));
  return writer.DetachBuffer();
}

GattCharacteristic FindCharacteristic(const GattDeviceService& service, const winrt::guid& id) {
  auto result = service.GetCharacteristicsForUuidAsync(id, BluetoothCacheMode::Cached).get();
  if (result.Status() != GattCommunicationStatus::Success || result.Characteristics().Size() == 0) return nullptr;
  return result.Characteristics().GetAt(0);
}

}  // namespace

struct AtvvRemote::Impl {
  Impl(HWND hwnd, UINT message) : hwnd_(hwnd), message_(message) {}

  ~Impl() {
    {
      std::lock_guard<std::mutex> lock(mutex_);
      stop_ = true;
    }
    cv_.notify_all();
    if (worker_.joinable()) worker_.join();
  }

  void Start() {
    std::lock_guard<std::mutex> lock(mutex_);
    if (started_) return;
    started_ = true;
    worker_ = std::thread([this] { Run(); });
  }

  void Write(std::vector<uint8_t> bytes) {
    {
      std::lock_guard<std::mutex> lock(mutex_);
      writes_.push_back(std::move(bytes));
    }
    cv_.notify_all();
  }

  std::vector<AtvvEvent> TakeEvents() {
    std::lock_guard<std::mutex> lock(mutex_);
    std::vector<AtvvEvent> out(std::make_move_iterator(events_.begin()), std::make_move_iterator(events_.end()));
    events_.clear();
    wake_posted_ = false;
    return out;
  }

  void Push(AtvvEvent event) {
    bool post = false;
    {
      std::lock_guard<std::mutex> lock(mutex_);
      events_.push_back(std::move(event));
      if (!wake_posted_) {
        wake_posted_ = true;
        post = true;
      }
    }
    if (post && !::PostMessage(hwnd_, message_, 0, 0)) {
      std::lock_guard<std::mutex> lock(mutex_);
      wake_posted_ = false;
    }
  }

  void Log(std::string text) { Push(AtvvEvent{"log", {}, std::move(text), 0}); }

  void Run() {
    winrt::init_apartment(winrt::apartment_type::multi_threaded);
    auto next_attach = std::chrono::steady_clock::now();
    auto next_subscribe = std::chrono::steady_clock::now();
    while (true) {
      std::deque<std::vector<uint8_t>> writes;
      bool resubscribe = false;
      {
        std::unique_lock<std::mutex> lock(mutex_);
        cv_.wait_for(lock, kTick, [this] { return stop_ || !writes_.empty() || resubscribe_; });
        if (stop_) break;
        writes.swap(writes_);
        resubscribe = resubscribe_;
        resubscribe_ = false;
      }
      const auto now = std::chrono::steady_clock::now();
      try {
        if (!device_) {
          if (now >= next_attach) {
            if (!TryAttach()) next_attach = now + kAttachRetry;
            next_subscribe = now;
          }
        } else if ((!subscribed_ && now >= next_subscribe) || resubscribe) {
          if (!Subscribe()) next_subscribe = now + kSubscribeRetry;
        }
        for (const auto& bytes : writes) DoWrite(bytes);
      } catch (const winrt::hresult_error& error) {
        Log("ATVV: WinRT error " + std::to_string(static_cast<int32_t>(error.code())) + ": " +
            winrt::to_string(error.message()));
      } catch (...) {
        Log("ATVV: unexpected error");
      }
    }
    Detach();
    winrt::uninit_apartment();
  }

  bool TryAttach() {
    const auto selector = BluetoothLEDevice::GetDeviceSelectorFromPairingState(true);
    const auto devices = DeviceInformation::FindAllAsync(selector).get();
    for (const auto& info : devices) {
      BluetoothLEDevice device = BluetoothLEDevice::FromIdAsync(info.Id()).get();
      if (!device) continue;
      auto services = device.GetGattServicesForUuidAsync(kService, BluetoothCacheMode::Cached).get();
      if (services.Status() != GattCommunicationStatus::Success || services.Services().Size() == 0) {
        device.Close();
        continue;
      }
      auto service = services.Services().GetAt(0);
      auto tx = FindCharacteristic(service, kTx);
      auto rx = FindCharacteristic(service, kRx);
      auto ctl = FindCharacteristic(service, kCtl);
      if (!tx || !rx || !ctl) {
        Log("ATVV: " + winrt::to_string(info.Name()) + " has the voice service but not all its characteristics");
        device.Close();
        continue;
      }
      device_ = device;
      tx_ = tx;
      rx_ = rx;
      ctl_ = ctl;
      ctl_token_ = ctl_.ValueChanged([this](const GattCharacteristic&, const GattValueChangedEventArgs& args) {
        Push(AtvvEvent{"ctl", ToBytes(args.CharacteristicValue()), {}, 0});
      });
      rx_token_ = rx_.ValueChanged([this](const GattCharacteristic&, const GattValueChangedEventArgs& args) {
        Push(AtvvEvent{"rx", ToBytes(args.CharacteristicValue()), {}, 0});
      });
      conn_token_ = device_.ConnectionStatusChanged([this](const BluetoothLEDevice& sender,
                                                             const winrt::Windows::Foundation::IInspectable&) {
        const bool connected = sender.ConnectionStatus() == BluetoothConnectionStatus::Connected;
        Push(AtvvEvent{"conn", {}, {}, connected ? 1 : 0});
        if (connected) {
          {
            std::lock_guard<std::mutex> lock(mutex_);
            resubscribe_ = true;
          }
          cv_.notify_all();
        }
      });
      attached_ = true;
      Push(AtvvEvent{"attached", {}, winrt::to_string(info.Name()), 0});
      Push(AtvvEvent{"conn", {}, {}, device_.ConnectionStatus() == BluetoothConnectionStatus::Connected ? 1 : 0});
      Subscribe();
      ClearIrTable();
      return true;
    }
    return false;
  }

  // A key with an IR code stored in the remote goes out as infrared; a key
  // without one goes over Bluetooth. A remote set up on a Google TV for a TV's
  // volume keeps those codes, so on a PC its Volume +/- send nothing Plezy can
  // see. An empty programming session (01 then 00) clears the table. Done on
  // each attach (once per Plezy run), so a remote that was set up on a Google
  // TV again and re-paired works with nothing else to do. Never touches any
  // other service (F000BBC0 is the firmware updater).
  void ClearIrTable() {
    try {
      auto services = device_.GetGattServicesForUuidAsync(kSetupService, BluetoothCacheMode::Cached).get();
      if (services.Status() != GattCommunicationStatus::Success || services.Services().Size() == 0) return;
      auto session = FindCharacteristic(services.Services().GetAt(0), kSetupSession);
      if (!session) return;
      const auto start = session.WriteValueAsync(ToBuffer({0x01}), GattWriteOption::WriteWithResponse).get();
      std::this_thread::sleep_for(std::chrono::milliseconds(300));
      const auto end = session.WriteValueAsync(ToBuffer({0x00}), GattWriteOption::WriteWithResponse).get();
      const bool ok = start == GattCommunicationStatus::Success && end == GattCommunicationStatus::Success;
      Log(std::string("Remote: cleared its IR table so Volume +/- come over Bluetooth: ") + (ok ? "ok" : "failed"));
    } catch (const winrt::hresult_error& e) {
      Log("Remote: IR table clear failed: " + winrt::to_string(e.message()));
    }
  }

  bool Subscribe() {
    if (!device_) return false;
    const auto notify = GattClientCharacteristicConfigurationDescriptorValue::Notify;
    const auto ctl_status = ctl_.WriteClientCharacteristicConfigurationDescriptorAsync(notify).get();
    const auto rx_status = rx_.WriteClientCharacteristicConfigurationDescriptorAsync(notify).get();
    subscribed_ = ctl_status == GattCommunicationStatus::Success && rx_status == GattCommunicationStatus::Success;
    if (!subscribed_) {
      Log("ATVV: turning on notifications failed (control " + std::to_string(static_cast<int>(ctl_status)) +
          ", audio " + std::to_string(static_cast<int>(rx_status)) + "); retrying");
    }
    Push(AtvvEvent{"subscribed", {}, {}, subscribed_ ? 1 : 0});
    return subscribed_;
  }

  void DoWrite(const std::vector<uint8_t>& bytes) {
    if (!tx_) {
      Log("ATVV: command dropped, no remote attached");
      return;
    }
    const auto result = tx_.WriteValueWithResultAsync(ToBuffer(bytes), GattWriteOption::WriteWithoutResponse).get();
    if (result.Status() != GattCommunicationStatus::Success) {
      Log("ATVV: command write failed, status " + std::to_string(static_cast<int>(result.Status())));
    }
  }

  void Detach() {
    try {
      if (ctl_) ctl_.ValueChanged(ctl_token_);
      if (rx_) rx_.ValueChanged(rx_token_);
      if (device_) {
        device_.ConnectionStatusChanged(conn_token_);
        device_.Close();
      }
    } catch (...) {
    }
    tx_ = nullptr;
    rx_ = nullptr;
    ctl_ = nullptr;
    device_ = nullptr;
    attached_ = false;
    subscribed_ = false;
  }

  HWND hwnd_;
  UINT message_;

  std::mutex mutex_;
  std::condition_variable cv_;
  std::deque<AtvvEvent> events_;
  std::deque<std::vector<uint8_t>> writes_;
  bool stop_ = false;
  bool started_ = false;
  bool wake_posted_ = false;
  bool resubscribe_ = false;
  std::thread worker_;

  std::atomic<bool> attached_{false};

  // Worker-thread only.
  BluetoothLEDevice device_{nullptr};
  GattCharacteristic tx_{nullptr};
  GattCharacteristic rx_{nullptr};
  GattCharacteristic ctl_{nullptr};
  winrt::event_token ctl_token_{};
  winrt::event_token rx_token_{};
  winrt::event_token conn_token_{};
  bool subscribed_ = false;
};

AtvvRemote::AtvvRemote(HWND notify_hwnd, UINT notify_message)
    : impl_(std::make_unique<Impl>(notify_hwnd, notify_message)) {}

AtvvRemote::~AtvvRemote() = default;

void AtvvRemote::Start() { impl_->Start(); }

void AtvvRemote::Write(std::vector<uint8_t> bytes) { impl_->Write(std::move(bytes)); }

std::vector<AtvvEvent> AtvvRemote::TakeEvents() { return impl_->TakeEvents(); }

bool AtvvRemote::attached() const { return impl_->attached_.load(); }

}  // namespace voice
