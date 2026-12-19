# Sailfish OS 5.1.0.11 for Asus Zenfone Max Pro M2 (X01BD)

[![Sailfish OS](https://img.shields.io/badge/Sailfish%20OS-5.1.0.11%20(cbeta)-blue.svg)](https://sailfishos.org/)
[![Android Base](https://img.shields.io/badge/Android%20Base-LineageOS%2018.1%20(Android%2011%20%2F%20API%2030)-green.svg)](https://github.com/LineageOS)
[![Kernel](https://img.shields.io/badge/Linux%20Kernel-4.4.261--perf%2B-orange.svg)](https://android.googlesource.com/kernel/msm/)
[![Architecture](https://img.shields.io/badge/Architecture-aarch64-brightgreen.svg)](https://en.wikipedia.org/wiki/AArch64)

This repository contains the complete Sailfish OS hardware adaptation, kernel patches, custom HAL daemons, configuration files, Glass Studio Liquid UI enhancements, and bootsplash implementation for the **ASUS Zenfone Max Pro M2** (`ASUS_X01BD` / `sdm660`).

---

## Device & Platform Specifications

| Item | Details |
| :--- | :--- |
| **Device Model** | ASUS Zenfone Max Pro M2 (`ZB630KL` / `ZB631KL`) |
| **Codename** | `X01BD` |
| **Chipset** | Qualcomm Snapdragon 660 (`sdm660`) Octa-Core Kryo 260 @ 2.2 GHz |
| **GPU** | Adreno 512 |
| **Base Android Version** | **LineageOS 18.1** (`android-11.0.0_r48`, Android 11 / R, API Level 30) |
| **Sailfish OS Version** | **5.1.0.11** (`cbeta`, `aarch64`) |
| **Linux Kernel** | `4.4.261-perf+` (`aarch64`) |
| **Display** | 6.26" IPS LCD, 1080 x 2280 pixels, 19:9 ratio (403 ppi) |
| **Battery** | 5000 mAh Li-Po / PM660 Fuel Gauge |

---

## Hardware Support & Status Matrix

| Subsystem | Status | Notes |
| :--- | :---: | :--- |
| **Display & Backlight** | **Working** | Native 1080x2280 resolution, smooth Adreno 512 HWC & Wayland compositing. |
| **Touchscreen** | **Working** | Novatek `nt36xxx` multi-touch driver, responsive gestures. |
| **Double Tap to Wake** | **Working** | Driver patched to emit `KEY_POWER` (`0x1FF` gesture mode) + MCE integration. |
| **Cellular Voice & SMS** | **Working** | Dual-SIM Dual-Standby (DSDS) via Qualcomm QTI RIL and oFono. |
| **Mobile Data (4G LTE)** | **Working** | Routed via custom native `hybris_netd` HIDL broker (`INetd::createOemNetwork`). |
| **Wi-Fi** | **Working** | `wlan0` (2.4 GHz 802.11 b/g/n via `prima` / `wlan` driver). ConnMan wlan1 filter applied. |
| **Bluetooth** | **Working** | BlueZ 5 + Bluebinder HIDL retry patch, A2DP audio streaming & pairing. |
| **Audio & Media** | **Working** | Earpiece, loudspeaker, and 3.5mm headset jack with microphone routed via custom PulseAudio policy. |
| **Sensors** | **Working** | STK3x3x Ambient Light Sensor (`stk3x3x-light`) & Proximity sensor (`stk3x3x-proximity`). |
| **Vibrator / Haptics** | **Working** | Native timed vibrator support via QPNP haptics HAL. |
| **Flashlight / Torch** | **Working** | Dual-LED flashlight via `/sys/class/leds/led:torch_0` and `led:torch_1`. |
| **Camera** | **Working** | DroidMedia integration for Sony IMX486 sensor (rear & front camera stills/recording). |
| **Battery & Charging** | **Working** | PM660 fuel gauge cutoff voltage lowered to 3200 mV to eliminate cliff drops on new replacement cells. |
| **GPS / GNSS** | **Working** | Qualcomm GNSS stack with GeoClue positioning. |
| **USB Connectivity** | **Working** | MTP file transfer, ADB debugging, USB tethering, and RNDIS Developer Mode. |
| **Boot Splash** | **Working** | Custom Linux initrd framebuffer takeover (`fb_splash`) displaying the native Sailfish OS logo. |
| **Waydroid (Android Apps)**| **Working** | LineageOS 17.1/18.1 container with custom fixed-volume RRO overlay preventing audio distortion. |
| **Glass Studio UI** | **Working** | Custom liquid frosted-glass UI theme, GPU compositor blur, and live control center. |
| **Fingerprint Scanner** | *In Progress* | CDFinger / Goodix fingerprint HAL binding in development. |
| **VoLTE (IMS)** | *Operator Dependent* | CSFB voice fallback works seamlessly; IMS registration varies by carrier profile. |

---

## Key Fixes & Architectural Enhancements

### 1. Battery % Cliff Drop & Premature Shutdown Fix (3200 mV Cutoff)
- **Problem**: When using newly manufactured replacement battery cells, the phone would suddenly drop from ~30% to 0% and shut down, yet immediately read ~34% once connected to a charger.
- **Root Cause**: Replacement aftermarket cells exhibit slightly higher equivalent series resistance (ESR ~214–280 mΩ). Under dynamic loads (modem bursts, CPU governor spikes up to 1.5–2.0 A), instantaneous $I \times R$ voltage sag tripped the Qualcomm PM660 fuel gauge's conservative software cutoff (`qcom,fg-cutoff-voltage = <3400>;`).
- **Fix**: Lowered the cutoff voltage in the device tree overlay from 3400 mV to 3200 mV ([msm-pm660-overlay.dtsi](kernel-patches/0001-battery-pm660-lower-cutoff-voltage.patch)):
  ```dts
  &pm660_fg {
      qcom,fg-cutoff-voltage = <3200>;
      qcom,fg-empty-voltage = <2800>;
  };
  ```
  This allows the PM660 fuel gauge algorithm to track the full electrochemical discharge curve without dropping prematurely to 0%.

### 2. Early Sailfish OS Boot Splash (Linux Framebuffer Takeover)
- **Problem**: The stock ASUS boot logo remained on the screen for the entire Linux and Sailfish OS initialization phase until Lipstick started up. Modifying the early ABL splash risked bricking the cryptographically signed bootloader (`abl` partition `mmcblk0p27`).
- **Fix**: Implemented a lightweight, statically linked boot splash utility in C ([fb_splash.c](bootsplash/fb_splash.c)) compiled against NDK r21 Clang with `compiler-rt`.
  - Directly opens `/dev/fb0` and allocates an ION framebuffer surface.
  - Automatically matches the native panel geometry: 1080 x 2280 @ 32bpp, with proper 4352-byte stride handling.
  - Decompresses and displays the native Sailfish OS logo from `/bootsplash.gz` early in the initrd sequence before Android HAL or Lipstick launches.
  - Keeps the logo cleanly centered until Lipstick and the Android Hardware Composer take over the display surface.

### 3. Glass Studio (Frosted Glass UI & Compositor Shaders)
- **Architecture**:
  - `Sailfish.Glass` QML Module ([QML/](glass-studio/QML/)): A centralized singleton (`GlassStyle.qml`) dynamic bridge connected to dconf (`/desktop/lipstick-jolla-home/glass/`), and reusable `GlassCard.qml` surface elements with configurable sheen, tint, and border glows.
  - **Compositor Blur Integration** ([lipstick-patches/](glass-studio/lipstick-patches/)): Patched `/usr/share/lipstick-jolla-home-qt5/compositor.qml` to connect `volumeBarVisible` and `notificationPreviewVisible` to `homeBlurSource`, providing real-time hardware-accelerated background blur behind overlays.
  - **Glass Studio Application & Settings Plugin** ([app/](glass-studio/app/) & [settings-plugin/](glass-studio/settings-plugin/)): An interactive configuration suite and Jolla Settings entry allowing live adjustment of:
    - Master Glass Theme toggle
    - Backdrop Opacity (15% to 92%)
    - Card Opacity (15% to 92%)
    - GPU Blur Strength (30% to 150%)
    - Glass Edge Sheen & Border Intensity
    - Corner Radius (6 px to 36 px)
    - One-tap presets (Frost, Aqua, Minimal, High Contrast)

### 4. Mobile Data & QTI RIL Routing (`hybris_netd`)
- **Problem**: In Android 11 (LineageOS 18.1), Qualcomm's proprietary telephony daemon (`netmgrd`) requires communication with Android's `netd` HIDL service (`android.system.net.netd@1.1::INetd`). Without a running Netd broker, cellular data calls stall and fail to establish route tables.
- **Fix**: Authored a custom, lightweight C++ HIDL service ([hybris_netd.cpp](droid-configs/sparse/usr/libexec/droid-hybris/system/bin/hybris_netd.cpp)):
  - Registers `android.system.net.netd@1.1::INetd` on the Android HIDL bus.
  - Fulfills `createOemNetwork` requests with valid OEM network IDs and firewall marks (`fwmark`).
  - Allows `netmgrd` and `rmnet_data` interfaces to establish cellular packet connections seamlessly while leaving Linux network routing to ConnMan.

### 5. Double Tap to Wake (DT2W)
- **Problem**: The Novatek `nt36xxx` touchscreen driver originally broadcast gesture events as `KEY_WAKEUP`, which Sailfish OS's MCE daemon does not treat as a display wake trigger without custom wake lock policies.
- **Fix**: Patched [nt36xxx.c](kernel-patches/0002-touchscreen-nvt36xxx-dt2w-gesture.patch) to remap double-tap gesture events directly to standard `KEY_POWER` and initialize `gesture_mode = 0x1FF`. Added MCE rules in `droid-configs/sparse/etc/mce/60-doubletap.conf` for rock-solid wake behavior.

### 6. Waydroid Fixed Volume RRO Overlay
- **Problem**: When playing media inside the Waydroid Android container, volume changes adjusted both the internal Android software mixer and Sailfish's PulseAudio master volume, resulting in non-linear attenuation and clipping.
- **Fix**: Built and deployed a runtime resource overlay (`WaydroidFixedVolume.apk` via [build_fixed_vol_rro.py](waydroid/build_fixed_vol_rro.py)) targeting `framework-res`:
  - Enforces `config_useFixedVolume = true`.
  - Android output remains at unity gain (1.0), delegating hardware volume scaling entirely to Sailfish OS's PulseAudio pipeline.

---

## Repository Structure

```
.
├── bootsplash/                # Linux early framebuffer boot splash
│   ├── bootsplash.gz         # Native 1080x2280 Sailfish OS logo payload
│   ├── fb_splash.c           # High-performance C framebuffer painter
│   ├── fb_splash             # Precompiled aarch64 static binary
│   └── sailfish_bootsplash_preview.png
├── device/                   # LineageOS 18.1 device tree for ASUS X01BD
│   ├── BoardConfig.mk        # Hybris configuration and partition definitions
│   ├── device.mk             # Device makefile
│   └── rootdir/              # Device init scripts and thermal engine configs
├── droid-configs/            # Sailfish OS device configuration RPM package
│   ├── patterns/             # Device adaptation package patterns
│   ├── rpm/                  # RPM packaging specs
│   └── sparse/               # Rootfs overrides (ofono, connman, mce, pulse, hybris_netd)
├── glass-studio/             # Liquid Glass UI theme & settings suite
│   ├── app/                  # Standalone Glass Studio app
│   ├── dconf/                # Default dconf schema configurations
│   ├── lipstick-patches/     # Compositor and UI frosted-glass patches
│   ├── QML/                  # Sailfish.Glass reusable QML plugin components
│   └── settings-plugin/      # Jolla Settings integration
├── kernel-patches/           # Custom kernel patches & defconfig
│   ├── 0001-battery-pm660-lower-cutoff-voltage.patch
│   ├── 0002-touchscreen-nvt36xxx-dt2w-gesture.patch
│   ├── 0003-defconfig-X01BD-sailfish-waydroid.patch
│   └── X01BD_defconfig       # Complete optimized Linux 4.4 kernel config
├── kickstarts/               # Jolla kickstart files for building rootfs images
│   └── Jolla-@RELEASE@-X01BD-@ARCH@.ks
├── rpm/                      # Hal and hal-version RPM build specifications
│   ├── droid-hal-X01BD.spec
│   └── droid-hal-version-X01BD.spec
└── waydroid/                 # Waydroid fixes & audio overlays
    ├── build_fixed_vol_rro.py
    └── WaydroidFixedVolume.apk
```

---

## Downloads & Release Artifacts

| Artifact | File Name | Size | SHA256 Checksum |
| :--- | :--- | :--- | :--- |
| **Recovery Flashable Zip** | `sailfishos-X01BD-5.1.0.11-recovery-flashable.zip` | ~539 MB | `ce563db544510bd6ea1450571388aab04159bb5d0d2b00e1235345944d20a405` |
| **Standalone Boot Image** | `boot.img` | 15 MB | `33bdf3d4185441fe0526de5f4ee111b47600d7adb06d0fd68602f9fad7b32ce2` |

---

## Flashing & Installation Guide

### Prerequisites
1. **Unlocked Bootloader**: Ensure your ASUS Zenfone Max Pro M2 bootloader is unlocked.
2. **Recovery**: TWRP 3.5+, OrangeFox, or PitchBlack Recovery (PBRP) installed.
3. **Stock Firmware Base**: Ensure your device has stock ASUS firmware (Version `WW-17.2018.2012.438` or `087`) on the underlying partitions for modem, DSP, and bootloader firmware.
4. **LineageOS 18.1 Base**: A compatible LineageOS 18.1 (`Android 11`) build flashed to provide the `/vendor` and base hal layer.

### One-Step Recovery Installation
1. Boot into recovery (Hold **Volume Down + Power**).
2. Perform a **Wipe**:
   - Wipe `System`, `Vendor`, `Data`, `Cache`, and `Dalvik / ART Cache`.
   - *(Recommended for first install)*: Select **Format Data** (type `yes`) to ensure clean unencrypted `ext4` storage.
3. Flash the **LineageOS 18.1** base zip (to populate `/system` and `/vendor`).
4. Flash **`sailfishos-X01BD-5.1.0.11-recovery-flashable.zip`**:
   - In TWRP, tap **Install** -> Select `sailfishos-X01BD-5.1.0.11-recovery-flashable.zip`.
   - Swipe to confirm flash.
   - The universal update-binary will automatically extract the complete configured rootfs into `/data/.stowaways/sailfishos`, setup mount points, and flash `boot.img` (including bootsplash and battery fixes) to `/dev/block/bootdevice/by-name/boot`.
5. Reboot to System. The device will display the initial ASUS splash for ~3 seconds, followed immediately by the native Sailfish OS boot splash, leading straight into the setup wizard and lockscreen.

---

## Building From Source (HADK Guide)

### 1. Set Up the Build Environment
Set up the Sailfish OS Hardware Adaptation Development Kit (HADK) container following the official Jolla documentation:
```bash
export RELEASE=5.1.0.11
export ARCH=aarch64
export DEVICE=X01BD
export VENDOR=asus
```

### 2. Sync Android Base Tree
```bash
mkdir -p ~/hadk/android && cd ~/hadk/android
repo init -u https://github.com/LineageOS/android.git -b lineage-18.1
git clone https://github.com/ajaysinha990/sailfishos-X01BD.git device/asus/X01BD
repo sync -c -j$(nproc)
```

### 3. Build Kernel & HAL
```bash
source build/envsetup.sh
breakfast lineage_X01BD-userdebug
make -j$(nproc) hybris-hal
```

### 4. Build Sailfish Packages
Enter the Platform SDK chroot:
```bash
sfos-chroot
cd ~/hadk/
rpm/dhd/helpers/build_packages.sh --hal
rpm/dhd/helpers/build_packages.sh --configs
rpm/dhd/helpers/build_packages.sh --mw
```

### 5. Generate Rootfs Image
```bash
cd ~/hadk/
sudo mic create fs --record-pkgs --pkgmgr=zypp \
    --arch=aarch64 \
    --tokenmap=ARCH:aarch64,RELEASE:$RELEASE,DEVICE:$DEVICE,PORT_ARCH:aarch64 \
    kickstarts/Jolla-$RELEASE-$DEVICE-aarch64.ks
```

---

## Enabling Glass Studio & Liquid UI
Once booted into Sailfish OS:
1. Open the **Settings** app.
2. Scroll to the **Glass Studio** entry (or launch the **Glass Studio** app from the app grid).
3. Toggle **Enable Frosted Glass** to activate the real-time compositor blur and translucent cards across the launcher folders, volume bar, notification banners, and events view.
4. Customize blur strength and backdrop opacity to your preference.

---

## Authors & Acknowledgments

- **Port Author**: Ajay Sinha ([@ajaysinha990](https://github.com/ajaysinha990))
- **Jolla & Sailfish OS Community**: For the HADK documentation, libhybris, and Silica framework.
- **LineageOS Contributors**: For the Android 11 base device tree and kernel sources for Snapdragon 660.
- **Waydroid Project**: For LXC Android container runtime and integration.

---

## License

- Kernel and device adaptations are released under the **GPLv2** / **Apache 2.0** licenses according to their respective upstream components.
- Glass Studio components and custom QML modules are licensed under the **MIT License**.
