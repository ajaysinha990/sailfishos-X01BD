# Sailfish OS 5.1.0.11 (Pispala) for ASUS ZenFone Max Pro M2 (X01BD / ZB631KL, SDM660)

[![Sailfish OS](https://img.shields.io/badge/Sailfish%20OS-5.1.0.11%20(Pispala)-blue.svg)](https://sailfishos.org/)
[![Android Base](https://img.shields.io/badge/Android%20Base-LineageOS%2018.1%20(Android%2011%20%2F%20API%2030)-green.svg)](https://github.com/LineageOS)
[![Kernel](https://img.shields.io/badge/Linux%20Kernel-4.4.261--perf%2B%20(sdm660)-orange.svg)](https://github.com/LineageOS/android_kernel_asus_sdm660)
[![Architecture](https://img.shields.io/badge/Architecture-aarch64-brightgreen.svg)](https://en.wikipedia.org/wiki/AArch64)
[![Release](https://img.shields.io/github/v/release/ajaysinha990/sailfishos-X01BD?label=Release)](https://github.com/ajaysinha990/sailfishos-X01BD/releases/tag/v5.1.0.11-X01BD)

Unofficial community **Sailfish OS 5.1.0.11 (Pispala)** hardware adaptation built with **HADK** / **libhybris** for the **ASUS ZenFone Max Pro M2** (`X01BD` / `ZB630KL` / `ZB631KL`, Qualcomm **SDM660**).

> **Note:** This is a community port built on top of LineageOS 18.1 (Android 11 / API 30). Configuration values below were verified against both this repository and a live booted `X01BD` running `final_boot.img` (`sha256: 33bdf3d4185441fe...`).

---

## Overview

| Property | Value (Verified on Repo & Live Device) |
| :--- | :--- |
| **Device** | ASUS ZenFone Max Pro (M2) (`ZB630KL` / `ZB631KL`) |
| **Codename** | `X01BD` (`ASUS_X01BD`, `ASUS_X01BD_1`, model `ASUS_X01BDA`) |
| **SoC** | Qualcomm Snapdragon 660 (`SDM660`) — 4× 2.2 GHz Kryo 260 Gold + 4× 1.8 GHz Kryo 260 Silver |
| **GPU** | Adreno 512 |
| **RAM / Storage** | 3 / 4 / 6 GB LPDDR4X; 32 / 64 GB eMCP; dedicated microSD (up to 1 TB) |
| **Display** | 6.26" IPS LCD, 1080 × 2280 (19:9, ~403 ppi, `pixel_ratio 1.75`, panel `qcom,mdss_dsi_nt36672ah_1080p_video_kd`) |
| **Cameras** | Rear: 12 MP f/1.8 (IMX486) + 5 MP f/2.4; Front: 13 MP f/2.0 |
| **Battery** | 5000 mAh Li-Po (PM660 FG; `charge_full=4884000`, `qcom,fg-cutoff-voltage=3200 mV`, `qcom,fg-empty-voltage=2800 mV`) |
| **Sailfish OS Version** | **5.1.0.11 (Pispala)**, `aarch64`, `SAILFISH_FLAVOUR=release`, `SAILFISH_BUILD=11` |
| **Android / HAL Base** | **LineageOS 18.1** (`18.1-20261001-microG-X01BD`, Android **11**, build `RQ3A.211001.001`, API `30`, system patch `2024-02-05`, vendor patch `2020-12-05`) |
| **Vendor Fingerprint** | `asus/WW_X01BD/ASUS_X01BD_1:10/QKQ1/17.2018.2012.434-20201203:user/release-keys` |
| **Kernel** | `Linux 4.4.261-perf+ #10 SMP PREEMPT Mon Dec 14 13:14:46 UTC 2026 aarch64` (`LineageOS/android_kernel_asus_sdm660`, `lineage-18.1` + `kernel-patches/`) |
| **Tested Firmware / Modem** | `SDM660.LA.3.0-30092-STD.PROD-1.193801.1` (`2020-08-26`), modem `MPSS.AT.3.1-00784-SDM660_GEN_PACK-1`, wlan `WLAN.HL.1.0.1.c2-00531-QCAHLSWMTPLZ-1`, btfm `BTFM.CHE.2.1.1.c2-00182-QCACHROMZ-1` |
| **SELinux** | Permissive (`/sys/fs/selinux/enforce = 0`) |
| **Shipped Android** | 8.1.0 |

---

## Hardware Status Table

Verified against the live booted `X01BD` device (daemons, sysfs, device tree, mounts) and maintainer confirmation.

| Subsystem | Status | Details |
| :--- | :---: | :--- |
| **Boot** | **Working** | `final_boot.img` (`sha256: 33bdf3d4...`) with initrd `fb_splash` Sailfish OS logo after the signed ABL ASUS logo. Rootfs mounted from `/dev/mmcblk0p67` (`ext4`); `/system_root` (`mmcblk0p13`) & `/vendor` (`mmcblk0p14`) mounted `ro` `ext4`. |
| **Display** | **Working** | 1080×2280 (`nt36672ah`) via Wayland/HWC (`lipstick` active, `WANT_ADRENO_QUIRKS`). Notch cutout (`[[335, 0, 410, 82]]`), rounded corners (`silica-configs.txt`), and gamma 1.7 ALS curve (`20als-defaults.ini`). |
| **Touch & DT2W** | **Working** | `NVTCapacitiveTouchScreen` (`event1`). `/proc/tpd_gesture=1`; `0002-touchscreen-nvt36xxx-dt2w-gesture.patch` remaps `GESTURE_EVENT_DOUBLE_CLICK` → `KEY_POWER` with `gesture_mode = 0x1FF`. MCE `doubletap/mode=1`. |
| **Audio** | **Working** | PulseAudio active with `sink.primary_output`, `sink.deep_buffer`, and `source.primary_input` (`module-droid-card.c`, `s16le 2ch 48000Hz`). Headset Jack & Button Jack (`event6`/`event7`) supported. |
| **Calls / SMS (Dual-SIM)** | **Working** | Dual-SIM via `qcrild` + `qcrild -c 2`, `ofono` with `00-slots.conf`, `dual-sim.conf` (`ExpectSlots+=slot2`, `/ril_1`), and `qti.conf` (`radioInterface=1.4`). Both `/ril_0` and `/ril_1` online. |
| **Mobile Data / VoLTE** | **Working** | Custom native `hybris_netd` (`android.system.net.netd@1.1::INetd`, `createOemNetwork`) running alongside `netmgrd` for `rmnet_data` routing. VoLTE/IMS availability may vary by carrier profile. |
| **Wi-Fi** | **Working** | `QCA_CLD_WLAN` / `ICNSS` (`wlan0` up & connected; `wlan1` down & blacklisted in `00-blacklist-wlan1.conf`). |
| **Bluetooth** | **Working** | `bluebinder` (+ `retry.conf`) and `bluetooth` active with `bt_power` and `hci0`. |
| **GPS / GNSS** | **Working** | `geoclue-provider-hybris-binder` and `geoclue-provider-mlsdb` configured; ConnMan GPS technology active on demand. |
| **Camera** | **Working** | `android.hardware.camera.provider@2.4-service`, `media.camera`, `jolla-camera`, and `jolla-camera-lockscreen` active with IMX486 blobs (`droidmedia` / `gstreamer1.0-droid`). |
| **Fingerprint** | **Working** | `/dev/focaltech_fp`, `/dev/fpsdev0`, `cdfinger_input` (`event2`), `android.hardware.biometrics.fingerprint@2.1-service_asus`, `sailfish-fpd`, `fpslave`, and `encsfa-fpd` running. |
| **Sensors** | **Working** | `sensorfwd`, `android.hardware.sensors@1.0-service`, `sensors.qti`; `stk3x3x-light` (`event3`) and `stk3x3x-proximity` (`event4`) under `/sys/class/sensors/`. |
| **USB / MTP / RNDIS** | **Working** | `usb-moded` (`developer_mode`, `mtp_mode`, `charging_only`). Live `rndis0` (`192.168.2.15/24`) works over `rndis_bam.rndis` (`ncm.0`, `ffs.mtp`, `ffs.adb`, `mtp.gs0`, `ptp.gs1` available) with SSH (`22`). |
| **Battery & Charging** | **Working** | PM660 DT confirmed `qcom,fg-cutoff-voltage = 3200` (`0x0c80`), `qcom,fg-empty-voltage = 2800` (`0x0af0`), `health=Good`, `charge_full=4884000`. |
| **LEDs / Torch / Vibrator** | **Working** | `vibrator` (`android.hardware.vibrator.IVibrator/default`), `led:torch_0/1/2`, `led:flash_0/1/2`, `torch-light0`, `subtorch-light0`, `red`/`green`/`blue`, `lcd-backlight`, `wled`. |
| **Waydroid** | **Working** | `HALIUM_11`, Android **11** (`lineage_waydroid_arm64-userdebug 11 RQ3A.211001.001`, `18.1-20250627-GAPPS-waydroid_arm64`), `binder_protocol=aidl3`, `puddlejumper` devices. Includes `WaydroidFixedVolume.apk` (`config_useFixedVolume`) at `/var/lib/waydroid/overlay/system/product/overlay/WaydroidFixedVolume/WaydroidFixedVolume.apk`. |
| **Glass Studio UI** | **Working** | Custom `Sailfish.Glass` QML module, compiled `sailfish-glass-ui` app, Jolla Settings plugin, dconf defaults, and verified Lipstick blur patches (pulled clean from the live device — 0 escaped quotes). |

---

## Downloads & Releases

- **Releases Page:** <https://github.com/ajaysinha990/sailfishos-X01BD/releases>
- **Latest Release Tag:** [`v5.1.0.11-X01BD`](https://github.com/ajaysinha990/sailfishos-X01BD/releases/tag/v5.1.0.11-X01BD)

| Artifact | Size | SHA-256 | MD5 |
| :--- | :--- | :--- | :--- |
| [`sailfishos-X01BD-5.1.0.11-recovery-flashable.zip`](https://github.com/ajaysinha990/sailfishos-X01BD/releases/download/v5.1.0.11-X01BD/sailfishos-X01BD-5.1.0.11-recovery-flashable.zip) | 575,871,143 B (~549.2 MiB) | `38a51b193abf20798f733d43ee444972b26665149a7d8b3ba9e13f9e83bf37b1` | `3758c1e0ebc74ece0749ab3b3d90136b` |
| [`final_boot.img`](https://github.com/ajaysinha990/sailfishos-X01BD/releases/download/v5.1.0.11-X01BD/final_boot.img) (label: `boot.img`) | 14,770,176 B (~14.1 MiB) | `33bdf3d4185441fe0526de5f4ee111b47600d7adb06d0fd68602f9fad7b32ce2` | `3c674c6a8ffdbf54ecbab08fd2830ad9` |
| [`lineage-18.1-20261001-microG-X01BD.zip`](https://download.lineage.microg.org/X01BD/lineage-18.1-20261001-microG-X01BD.zip) *(external base ROM)* | 957,476,107 B (~913.1 MiB) | `5ef533c684a357fedd42af18bc11fa342094011cf01d26b7d2831e200d0ccc25` | — |

---

## Installation Instructions

Verified against `META-INF/com/google/android/update-binary` inside `sailfishos-X01BD-5.1.0.11-recovery-flashable.zip` and live mount units (`system_root.mount`, `system.mount`).

### Prerequisites

1. **Unlocked bootloader** on ASUS ZenFone Max Pro M2 (`X01BD` / `ASUS_X01BD` / `ASUS_X01BD_1`).
2. **Custom recovery** supporting POSIX shell `update-binary` scripts — tested on **`TWRP 3.7.0_12-1`** (4.19 kernel build by SonicBSV); also compatible with OrangeFox / PBRP.
3. **Stock ASUS firmware & modem** on underlying partitions:
   - **Live working device runs:** `SDM660.LA.3.0-30092-STD.PROD-1.193801.1` (`2020-08-26`, modem `MPSS.AT.3.1-00784-SDM660_GEN_PACK-1`, vendor security patch `2020-12-05`).
   - Minimum listed in `device/board-info.txt`: `16.2017.1908.070` / `2019-09-03 16:24:00`.
4. **LineageOS 18.1 (Android 11) base zip** for `X01BD` — populates `/system` (mounted read-only `ext4` from `/dev/disk/by-partlabel/system`) and `/vendor`.
5. **Unencrypted `/data`** formatted as `ext4` (the installer also attempts `f2fs` fallback, and recommends `ext4`).
6. **Back up your data** before wiping/formatting.

### Step-by-Step Flashing (Recovery)

1. Boot into recovery (**Volume Down + Power**).
2. **Wipe / Format:**
   - Wipe `System`, `Vendor`, `Data`, `Cache`, and `Dalvik / ART Cache`.
   - For a clean first install, run **Format Data** (type `yes`) so `/data` is unencrypted `ext4`.
3. **Flash the LineageOS 18.1 base zip** (populates `/system` and `/vendor`).
   - `[TODO]` Confirm whether rebooting back into recovery is needed after Format Data / LineageOS flash.
4. **Push and flash the Sailfish OS zip:**
   ```bash
   adb push sailfishos-X01BD-5.1.0.11-recovery-flashable.zip /sdcard/
   ```
   In recovery, select **Install** → `sailfishos-X01BD-5.1.0.11-recovery-flashable.zip` → swipe to flash.
5. **What the installer does (`update-binary`):**
   - Portable `#!/sbin/sh` script (avoids `SIGBUS` / `signal: 7` seen with compiled ELF updater binaries in TWRP).
   - Checks `ro.product.device` / `ro.build.product` / `ro.product.vendor.device` (warns on mismatch).
   - Mounts `/dev/block/bootdevice/by-name/userdata` at `/data` (`ext4`, fallback `f2fs`).
   - Clears `/data/.stowaways/sailfishos`, extracts `sailfishos-rootfs.tar.gz` into `/data/.stowaways/sailfishos` (streaming pipe with `/data/sailfishos-rootfs.tar.gz` buffered fallback), and creates `system/` and `vendor/` (`0755`).
   - Flashes `boot.img` to `/dev/block/bootdevice/by-name/boot` (fallback `/dev/block/mmcblk0p12`).
   - Runs `sync` and unmounts `/data`.
6. **Reboot to System.**
   - Boot sequence: signed ABL ASUS logo (~3 s) → `fb_splash` centered Sailfish OS logo → Lipstick setup wizard / lockscreen.

---

## Building from Source (HADK)

This repository holds the adaptation tree, kernel patches, RPM specs, kickstart, and add-ons — not full LineageOS or kernel source trees.

### Repository Layout

```text
.
├── bootsplash/        # Early initrd framebuffer splash (fb_splash.c, prebuilt aarch64 binary, bootsplash.gz, preview PNG)
├── device/            # LineageOS 18.1 device/asus/X01BD tree (BoardConfig.mk, device.mk, overlays, rootdir, manifest.xml)
├── droid-configs/     # droid-config-X01BD.spec, RPM patterns, and sparse/ rootfs overrides (ofono incl. dual-sim.conf, connman, mce, pulse, systemd, hybris_netd)
├── glass-studio/      # Clean Sailfish.Glass QML module, compiled sailfish-glass-ui app, Jolla Settings plugin, dconf defaults, verified lipstick patches
├── kernel-patches/    # 3 patches (PM660 3200 mV cutoff, NVT DT2W, defconfig) + X01BD_defconfig
├── kickstarts/        # Jolla-@RELEASE@-X01BD-@ARCH@.ks
├── rpm/               # droid-hal-X01BD.spec and droid-hal-version-X01BD.spec
├── waydroid/          # WaydroidFixedVolume.apk and build_fixed_vol_rro.py
└── docs/              # Community announcement drafts (COMMUNITY_POSTS.md)
```

### Build Summary

1. Set target environment (see official Sailfish OS [HADK](https://docs.sailfishos.org/Develop/HADK/) docs):
   ```bash
   export RELEASE=5.1.0.11
   export ARCH=aarch64
   export DEVICE=X01BD
   export VENDOR=asus
   ```
2. Sync LineageOS 18.1 (`https://github.com/LineageOS/android.git`, `-b lineage-18.1`), `android_device_asus_sdm660-common` (`device/lineage.dependencies`), and kernel `https://github.com/LineageOS/android_kernel_asus_sdm660` (`lineage-18.1`). Place `device/` at `device/asus/X01BD` and apply `kernel-patches/0001`–`0003`. `[TODO]` Document `vendor/asus/X01BD` source or extraction via `device/extract-files.sh`.
3. Build `hybris-hal` with `lunch lineage_X01BD-userdebug` (`rpm/droid-hal-X01BD.spec`).
4. Build Sailfish RPM packages in the Platform SDK chroot using `rpm/droid-hal-X01BD.spec`, `rpm/droid-hal-version-X01BD.spec`, and `droid-configs/rpm/droid-config-X01BD.spec`.
5. Build the rootfs image using `mic` and `kickstarts/Jolla-@RELEASE@-X01BD-@ARCH@.ks`.
6. `[TODO]` Commit the `bootsplash` initrd rebuild script and recovery zip packaging script if reproducible builds from git are desired.

---

## Known Issues & Troubleshooting

- **Early ~3 s ASUS logo:** Hardcoded in the signed `abl` partition; only the Linux/initrd handoff is replaced by `bootsplash/fb_splash` to avoid bricking.
- **SELinux runs permissive:** Confirmed live (`/sys/fs/selinux/enforce = 0`); `fix-kmsg.conf` loads `precompiled_sepolicy` and sets permissive mode.
- **Fingerprint HAL version naming:** `device/manifest.xml` (`vendor.focaltech.fingerprint@1.0`), `proprietary-files.txt` / live binary (`android.hardware.biometrics.fingerprint@2.1-service_asus`), and the patterns comment (`@2.2`) use different version labels, though the stack runs live.
- **Waydroid image not bundled in zip:** Waydroid uses `HALIUM_11` Android 11 images under `/etc/waydroid-extra/images/` (`lineage_waydroid_arm64` GAPPS, `puddlejumper`/`aidl3`). `[TODO]` Document Waydroid installation commands.
- **Battery cliff drops on aftermarket cells:** Fixed via `0001-battery-pm660-lower-cutoff-voltage.patch` (`3400` mV → `3200` mV), verified live in `/sys/firmware/devicetree/base/.../qcom,fg-cutoff-voltage`.
- **Updated release zip:** The rebuilt `sailfishos-X01BD-5.1.0.11-recovery-flashable.zip` (`sha256: 38a51b19...`) includes the clean `glass-studio/` files, `dual-sim.conf`, and fixed `WaydroidFixedVolume.apk` overlay path.
- **Waydroid build script paths:** `waydroid/build_fixed_vol_rro.py` contains hard-coded local scratch paths if rebuilding the RRO APK from source.

---

## Credits & License

### Contributors & Upstream Credits

Git commit history in this repository contains commits by:

- **Ajay Sinha** (`@ajaysinha990`) — port maintainer, kernel patches, `hybris_netd`, `bootsplash`, Glass Studio, Waydroid overlay, and release packaging.

File copyright headers and dependencies credit:

- **The LineageOS Project** — `device/asus/X01BD` (`lineage-18.1`), `android_device_asus_sdm660-common`, and `android_kernel_asus_sdm660` (`lineage-18.1`).
- **The Linux Foundation** — `device/manifest.xml`, `device/rootdir/etc/init.device.rc`, `audio_policy_configuration.xml`.
- **The Android Open Source Project (AOSP)** — device overlays and `audio_policy_configuration.xml`.
- **Jolla / Sailfish OS / Mer & Nemo Mobile** — HADK, Platform SDK, `libhybris`, `droid-hal-device`, `droid-configs-device`, and `nemo:/devel:/hw:/common` repositories.
- **Waydroid Project** — Android 11 container runtime (`HALIUM_11`).
- `[TODO]` Add credits for any other SDM660 Sailfish OS porters you consulted.

### License

- Original port code (`bootsplash/`, `hybris_netd.cpp`, `glass-studio/` QML, `waydroid/build_fixed_vol_rro.py`) is licensed under the **MIT License** — see [`LICENSE`](LICENSE) and SPDX headers in each source file.
- Upstream/third-party files keep their original licenses: `Apache-2.0` (`device/` LineageOS files), BSD 3-Clause (`manifest.xml`, `init.device.rc`), and **GPL-2.0-only** for Linux kernel patches (`kernel-patches/*.patch`, matching `LineageOS/android_kernel_asus_sdm660`).
