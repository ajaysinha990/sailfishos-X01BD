// Copyright (c) 2026 Ajay Sinha
// SPDX-License-Identifier: MIT

#define LOG_TAG "hybris_netd"

#include <android/system/net/netd/1.1/INetd.h>
#include <hidl/HidlTransportSupport.h>
#include <log/log.h>

#include <atomic>
#include <cstdint>
#include <mutex>

using ::android::hardware::Void;
using ::android::hardware::Return;
using ::android::hardware::hidl_string;
using ::android::system::net::netd::V1_0::INetd;
using StatusCode = ::android::system::net::netd::V1_0::INetd::StatusCode;
using INetdV1_1 = ::android::system::net::netd::V1_1::INetd;

namespace {

constexpr uint32_t kHandleMagic = 0xcafed00d;
constexpr uint32_t kMinOemNetId = 1;
constexpr uint32_t kMaxOemNetId = 50;

class HybrisNetdService : public INetdV1_1 {
public:
    Return<void> createOemNetwork(createOemNetwork_cb _hidl_cb) override {
        uint32_t netId = nextNetId_++;
        if (netId > kMaxOemNetId) {
            nextNetId_ = kMinOemNetId + 1;
            netId = kMinOemNetId;
        }
        uint64_t handle = (static_cast<uint64_t>(netId) << 32) | kHandleMagic;
        // Fwmark: netId (16b) | explicitlySelected (1b) | protectedFromVpn (1b) | PERMISSION_SYSTEM=3 (2b)
        uint32_t fwmark = (netId & 0xffffu) | (1u << 16) | (1u << 17) | (3u << 18);
        ALOGI("createOemNetwork -> netId=%u handle=0x%llx fwmark=0x%x",
              netId, static_cast<unsigned long long>(handle), fwmark);
        _hidl_cb(handle, fwmark, StatusCode::OK);
        return Void();
    }

    Return<StatusCode> destroyOemNetwork(uint64_t networkHandle) override {
        ALOGI("destroyOemNetwork(0x%llx) -> OK",
              static_cast<unsigned long long>(networkHandle));
        return StatusCode::OK;
    }

    Return<StatusCode> addRouteToOemNetwork(
            uint64_t networkHandle, const hidl_string& ifname,
            const hidl_string& destination, const hidl_string& nexthop) override {
        ALOGI("addRouteToOemNetwork(0x%llx, %s, %s, %s) -> OK (stub)",
              static_cast<unsigned long long>(networkHandle),
              ifname.c_str(), destination.c_str(), nexthop.c_str());
        return StatusCode::OK;
    }

    Return<StatusCode> removeRouteFromOemNetwork(
            uint64_t networkHandle, const hidl_string& ifname,
            const hidl_string& destination, const hidl_string& nexthop) override {
        ALOGI("removeRouteFromOemNetwork(0x%llx, %s, %s, %s) -> OK (stub)",
              static_cast<unsigned long long>(networkHandle),
              ifname.c_str(), destination.c_str(), nexthop.c_str());
        return StatusCode::OK;
    }

    Return<StatusCode> addInterfaceToOemNetwork(
            uint64_t networkHandle, const hidl_string& ifname) override {
        ALOGI("addInterfaceToOemNetwork(0x%llx, %s) -> OK (stub)",
              static_cast<unsigned long long>(networkHandle), ifname.c_str());
        return StatusCode::OK;
    }

    Return<StatusCode> removeInterfaceFromOemNetwork(
            uint64_t networkHandle, const hidl_string& ifname) override {
        ALOGI("removeInterfaceFromOemNetwork(0x%llx, %s) -> OK (stub)",
              static_cast<unsigned long long>(networkHandle), ifname.c_str());
        return StatusCode::OK;
    }

    Return<StatusCode> setIpForwardEnable(bool enable) override {
        ALOGI("setIpForwardEnable(%d) -> OK (stub)", enable ? 1 : 0);
        return StatusCode::OK;
    }

    Return<StatusCode> setForwardingBetweenInterfaces(
            const hidl_string& inputIfName, const hidl_string& outputIfName, bool enable) override {
        ALOGI("setForwardingBetweenInterfaces(%s, %s, %d) -> OK (stub)",
              inputIfName.c_str(), outputIfName.c_str(), enable ? 1 : 0);
        return StatusCode::OK;
    }

private:
    std::atomic<uint32_t> nextNetId_{kMinOemNetId};
};

}  // namespace

int main() {
    ALOGI("Starting hybris_netd HIDL stub (android.system.net.netd@1.1::INetd/default)");
    ::android::hardware::configureRpcThreadpool(2, true);
    ::android::sp<INetdV1_1> service = new HybrisNetdService();
    ::android::status_t status = service->registerAsService("default");
    if (status != ::android::OK) {
        ALOGE("Failed to register INetd@1.1 service: %d", status);
        return 1;
    }
    ALOGI("Registered android.system.net.netd@1.1::INetd/default successfully");
    ::android::hardware::joinRpcThreadpool();
    return 0;
}
