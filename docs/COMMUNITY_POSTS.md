# Community Announcement Drafts

These drafts are **not** auto-published. After posting **Draft A** on the Sailfish OS Forum, replace `<FORUM_THREAD_URL>` in Draft B and paste it into the Sailfish OS Community Hardware Adaptations wiki page.

---

## Draft A — Sailfish OS Forum Thread

**Category:** Hardware Adaptation  
**Title:** `[Unofficial] Sailfish OS 5.1.0.11 (Pispala) for ASUS ZenFone Max Pro M2 (X01BD / ZB631KL)`

```markdown
I'm sharing an unofficial community port of **Sailfish OS 5.1.0.11 (Pispala)** for the **ASUS ZenFone Max Pro M2** (`X01BD` / `ZB630KL` / `ZB631KL`, Qualcomm SDM660).

### Links
- **GitHub (adaptation, patches, configs):** https://github.com/ajaysinha990/sailfishos-X01BD
- **Releases & Downloads:** https://github.com/ajaysinha990/sailfishos-X01BD/releases/tag/v5.1.0.11-X01BD
- **Kernel base:** https://github.com/LineageOS/android_kernel_asus_sdm660 (`lineage-18.1`, Linux `4.4.261`) + patches in `kernel-patches/`

### Build Base
- **Sailfish OS:** `5.1.0.11 (Pispala)` (`aarch64`, flavour `release`, build `11`)
- **Android / libhybris base:** LineageOS 18.1 (`18.1-20261001-microG-X01BD`, Android `11` / `RQ3A.211001.001`, API `30`, system patch `2024-02-05`, vendor patch `2020-12-05`)
- **Kernel:** `4.4.261-perf+` with PM660 battery cutoff (`3200 mV`), Novatek `nt36xxx` DT2W (`KEY_POWER`), and Waydroid/LXC defconfig patches
- **Tested firmware/modem:** `SDM660.LA.3.0-30092-STD.PROD-1.193801.1` (`2020-08-26`, `MPSS.AT.3.1-00784-SDM660_GEN_PACK-1`)
- **SELinux:** Permissive (`0`)

### Hardware Status
- **Working:**
  - Boot (`fb_splash` Sailfish OS initrd logo after signed ABL ASUS logo)
  - Display (`1080×2280` `nt36672ah`, notch cutout, rounded corners, ALS curve)
  - Touch & DT2W (`NVTCapacitiveTouchScreen`, `/proc/tpd_gesture=1`, MCE `doubletap/mode=1`)
  - Audio (`module-droid-card.c`, `48 kHz` `primary_output`/`deep_buffer`/`primary_input`, headset jack & buttons)
  - Dual-SIM Calls/SMS (`qcrild` + `qcrild -c 2`, `dual-sim.conf` `/ril_0` & `/ril_1`, `qti.conf`)
  - Mobile Data (`hybris_netd` HIDL broker + `netmgrd`; VoLTE/IMS carrier-dependent)
  - Wi-Fi (`QCA_CLD_WLAN`, `wlan1` blacklisted), Bluetooth (`bluebinder`), GPS (`geoclue-provider-hybris-binder`)
  - Camera (`camera.provider@2.4`, `droidmedia`, IMX486), Sensors (`stk3x3x` light/proximity), Vibrator/LEDs/Torch
  - Fingerprint (`/dev/focaltech_fp`, `fingerprint@2.1-service_asus`, `sailfish-fpd`, `fpslave`)
  - USB (`developer_mode` / `mtp_mode` / `charging_only`; RNDIS/SSH via `rndis_bam.rndis`)
  - Battery & Charging (PM660 cutoff lowered to `3200 mV` to prevent early 0% drops on replacement cells)
  - Waydroid (`HALIUM_11`, Android 11 `lineage_waydroid_arm64`, `puddlejumper`/`aidl3` + `WaydroidFixedVolume.apk` overlay)
  - Glass Studio UI (`Sailfish.Glass` QML module, compiled `sailfish-glass-ui` app, Settings plugin, Lipstick blur)
- **Notes / Caveats:**
  - Early ~3 s ASUS logo is hardcoded in signed ABL and cannot be safely replaced
  - SELinux runs permissive (`0`)
  - Waydroid Android images are not bundled in the flashable zip

### Installation Overview
1. Unlock bootloader and install a custom recovery (tested on `TWRP 3.7.0_12-1`, 4.19 kernel build by SonicBSV; OrangeFox / PBRP compatible).
2. Ensure compatible stock ASUS firmware/modem (tested on `SDM660.LA.3.0-30092-STD.PROD-1.193801.1`, `2020-08-26`).
3. Wipe `System`, `Vendor`, `Data`, `Cache`, `Dalvik/ART` (format Data as unencrypted `ext4` for first install).
4. Flash LineageOS 18.1 base zip: https://download.lineage.microg.org/X01BD/lineage-18.1-20261001-microG-X01BD.zip (`SHA-256: 5ef533c684a357fedd42af18bc11fa342094011cf01d26b7d2831e200d0ccc25`).
5. Flash `sailfishos-X01BD-5.1.0.11-recovery-flashable.zip` (POSIX `#!/sbin/sh` `update-binary`).
6. Reboot to Sailfish OS.

### Checksums (`v5.1.0.11-X01BD`)
- `sailfishos-X01BD-5.1.0.11-recovery-flashable.zip` — SHA-256: `38a51b193abf20798f733d43ee444972b26665149a7d8b3ba9e13f9e83bf37b1`
- `final_boot.img` — SHA-256: `33bdf3d4185441fe0526de5f4ee111b47600d7adb06d0fd68602f9fad7b32ce2`

Feedback, bug reports, and test results are welcome on GitHub Issues or in this thread.
```

---

## Draft B — Sailfish OS "Community Hardware Adaptations" Wiki Row

Paste under the `Sailfish OS 5.1.0 (Pispala)` section (replace `<FORUM_THREAD_URL>` after creating the forum thread):

```markdown
| ASUS ZenFone Max Pro M2 (X01BD) | ajaysinha990 | [GitHub](https://github.com/ajaysinha990/sailfishos-X01BD), [Thread](<FORUM_THREAD_URL>) | 5.1.0.11 |
```

---

## Draft C — XDA Forums Thread

**Section:** Asus Zenfone Max Pro M2 ROMs, Kernels, Recoveries  
**Title:** `[OS][UNOFFICIAL] Sailfish OS 5.1.0.11 (Pispala) for ASUS ZenFone Max Pro M2 [X01BD]`

```bbcode
[CENTER]
[SIZE=6][B]Sailfish OS 5.1.0.11 (Pispala) for ASUS ZenFone Max Pro M2 [X01BD / ZB631KL][/B][/SIZE]
[SIZE=3]Unofficial community port built with HADK / libhybris on a LineageOS 18.1 (Android 11) base.[/SIZE]

[URL="https://github.com/ajaysinha990/sailfishos-X01BD"]GitHub Repository[/URL] | [URL="https://github.com/ajaysinha990/sailfishos-X01BD/releases/tag/v5.1.0.11-X01BD"]Downloads (Releases)[/URL] | [URL="https://github.com/LineageOS/android_kernel_asus_sdm660"]Kernel Source (GPL)[/URL]
[/CENTER]

[B]Disclaimer:[/B] Flashing custom software carries risk of data loss or bricking. Always back up your data and verify checksums before flashing.

[SIZE=4][B]Build Details[/B][/SIZE]
[LIST]
[*][B]OS:[/B] Sailfish OS 5.1.0.11 (Pispala), aarch64, release flavour
[*][B]Base:[/B] LineageOS 18.1 (18.1-20261001-microG-X01BD, Android 11 / RQ3A.211001.001, API 30)
[*][B]Kernel:[/B] Linux 4.4.261-perf+ (LineageOS/android_kernel_asus_sdm660, lineage-18.1 + repo patches)
[*][B]Firmware tested:[/B] SDM660.LA.3.0-30092-STD.PROD-1.193801.1 (2020-08-26, MPSS.AT.3.1-00784-SDM660_GEN_PACK-1)
[*][B]Supported models:[/B] X01BD / ZB630KL / ZB631KL (ASUS_X01BD, ASUS_X01BD_1)
[/LIST]

[SIZE=4][B]Working[/B][/SIZE]
[LIST]
[*]Boot (custom initrd Sailfish OS framebuffer boot splash after signed ASUS ABL logo)
[*]Display (1080x2280 nt36672ah, notch cutout, rounded corners, auto-brightness curve)
[*]Touchscreen & Double Tap to Wake (Novatek nt36xxx patched to emit KEY_POWER)
[*]Audio (PulseAudio module-droid-card 48 kHz, speaker, earpiece, headset jack & buttons)
[*]Dual-SIM Calls & SMS (qcrild x2, /ril_0 & /ril_1, oFono qti)
[*]Mobile Data (custom hybris_netd HIDL broker + netmgrd)
[*]Wi-Fi (QCA_CLD_WLAN; wlan1 blacklisted)
[*]Bluetooth (bluebinder + BlueZ)
[*]GPS / GNSS (geoclue-provider-hybris-binder)
[*]Camera (camera.provider@2.4, droidmedia, IMX486)
[*]Fingerprint (/dev/focaltech_fp, fingerprint@2.1-service_asus, sailfish-fpd)
[*]Sensors (stk3x3x light/proximity, sensors.qti, sensorfwd), Vibrator, LEDs, Dual Torch
[*]USB (MTP, developer_mode, charging_only, RNDIS/SSH via rndis_bam.rndis)
[*]Battery & Charging (PM660 cutoff lowered from 3400 mV to 3200 mV)
[*]Waydroid (HALIUM_11, Android 11 lineage_waydroid_arm64 + WaydroidFixedVolume RRO overlay)
[*]Glass Studio UI (Sailfish.Glass QML, compiled app, Jolla Settings plugin, Lipstick blur)
[/LIST]

[SIZE=4][B]Notes / Limitations[/B][/SIZE]
[LIST]
[*]Early ~3s ASUS bootloader logo is hardcoded in the signed ABL partition and cannot be safely replaced.
[*]SELinux runs permissive (enforce=0).
[*]VoLTE / IMS varies by carrier profile.
[*]Waydroid Android images are not bundled in the Sailfish OS zip.
[/LIST]

[SIZE=4][B]Downloads[/B][/SIZE]
[LIST]
[*][URL="https://github.com/ajaysinha990/sailfishos-X01BD/releases/download/v5.1.0.11-X01BD/sailfishos-X01BD-5.1.0.11-recovery-flashable.zip"]sailfishos-X01BD-5.1.0.11-recovery-flashable.zip[/URL] (~549.2 MiB)
  SHA-256: [CODE]38a51b193abf20798f733d43ee444972b26665149a7d8b3ba9e13f9e83bf37b1[/CODE]
[*][URL="https://github.com/ajaysinha990/sailfishos-X01BD/releases/download/v5.1.0.11-X01BD/final_boot.img"]final_boot.img[/URL] (~14.1 MiB, standalone boot image)
  SHA-256: [CODE]33bdf3d4185441fe0526de5f4ee111b47600d7adb06d0fd68602f9fad7b32ce2[/CODE]
[*][URL="https://download.lineage.microg.org/X01BD/lineage-18.1-20261001-microG-X01BD.zip"]lineage-18.1-20261001-microG-X01BD.zip[/URL] (~913.1 MiB, required base ROM)
  SHA-256: [CODE]5ef533c684a357fedd42af18bc11fa342094011cf01d26b7d2831e200d0ccc25[/CODE]
[/LIST]

[SIZE=4][B]Flashing Instructions[/B][/SIZE]
[LIST=1]
[*]Ensure your bootloader is unlocked and a custom recovery (tested on TWRP 3.7.0_12-1, 4.19 kernel build by SonicBSV; OrangeFox / PBRP compatible) is installed.
[*]Ensure compatible stock ASUS firmware/modem is flashed (tested on SDM660.LA.3.0-30092-STD.PROD-1.193801.1, 2020-08-26).
[*]Boot into recovery (Volume Down + Power).
[*]Wipe System, Vendor, Data, Cache, and Dalvik/ART Cache. For a clean install, Format Data (type [CODE]yes[/CODE]) for unencrypted ext4.
[*]Flash the LineageOS 18.1 base zip (required for /system and /vendor).
[*]Flash [CODE]sailfishos-X01BD-5.1.0.11-recovery-flashable.zip[/CODE]. The POSIX shell update-binary extracts the rootfs to [CODE]/data/.stowaways/sailfishos[/CODE] and flashes [CODE]boot.img[/CODE] to the boot partition.
[*]Reboot to System.
[/LIST]

[SIZE=4][B]Kernel Source (GPL Compliance)[/B][/SIZE]
[LIST]
[*]Upstream kernel source: [URL="https://github.com/LineageOS/android_kernel_asus_sdm660"]https://github.com/LineageOS/android_kernel_asus_sdm660[/URL] (branch: [CODE]lineage-18.1[/CODE])
[*]Device kernel patches & defconfig: [URL="https://github.com/ajaysinha990/sailfishos-X01BD/tree/main/kernel-patches"]https://github.com/ajaysinha990/sailfishos-X01BD/tree/main/kernel-patches[/URL]
[*][TODO: If XDA requires a single forked kernel repo with patches pre-applied, link your forked repository/commit here.]
[/LIST]

[SIZE=4][B]Credits[/B][/SIZE]
[LIST]
[*]Port maintainer: Ajay Sinha (@ajaysinha990)
[*]The LineageOS Project (X01BD & sdm660-common device trees and kernel source)
[*]The Linux Foundation & AOSP (HAL manifests, audio policy, overlays)
[*]Jolla / Sailfish OS / Mer & Nemo Mobile (HADK, libhybris, Platform SDK)
[*]Waydroid Project (HALIUM_11 Android 11 container)
[*][TODO: Credit any additional SDM660 porters or testers]
[/LIST]

[B]Version Information[/B]
[LIST]
[*]Status: Unofficial / Beta
[*]Sailfish OS Version: 5.1.0.11 (Pispala)
[*]Base Android Version: 11 (LineageOS 18.1)
[*]Kernel: Linux 4.4.261-perf+
[*]Release Date: 2026-12-19
[/LIST]
```
