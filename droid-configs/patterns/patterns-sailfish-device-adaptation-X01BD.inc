%package -n patterns-sailfish-device-adaptation-X01BD
Summary: Jolla HW Adaptation X01BD
Requires: droid-hal-X01BD
Requires: droid-hal-X01BD-detritus
Requires: droid-hal-X01BD-img-boot
Requires: droid-hal-X01BD-kernel-modules
Requires: droid-config-X01BD-sailfish
Requires: droid-config-X01BD-pulseaudio-settings
Requires: droid-config-X01BD-policy-settings
Requires: droid-config-X01BD-preinit-plugin
Requires: droid-config-X01BD-flashing
Requires: droid-config-X01BD-bluez5
Requires: droid-hal-version-X01BD

# Hybris packages
Requires: libhybris-libEGL
Requires: libhybris-libGLESv2
Requires: libhybris-libwayland-egl

# Sensors
Requires: hybris-libsensorfw-qt5-binder

# Vibra
Requires: ngfd-plugin-native-vibrator
Requires: libngf-qt5-qtfeedback

# Needed for /dev/touchscreen symlink
Requires: qt5-plugin-generic-evdev

# Audio (Android 11 Qualcomm HIDL + dummy AudioFlinger passthrough)
Requires: pulseaudio-modules-droid
Requires: pulseaudio-modules-droid-hidl
Requires: audiosystem-passthrough-dummy-af

# for audio recording to work:
Requires: qt5-qtmultimedia-plugin-mediaservice-gstmediacapture

# Graphics
Requires: qt5-qtwayland-wayland_egl
Requires: qt5-qpa-hwcomposer-plugin
Requires: qtscenegraph-adaptation

# Media / Camera via droidmedia
Requires: droidmedia
Requires: gstreamer1.0-droid
Obsoletes: gmp-droid

# Notification LEDs
Requires: mce-plugin-libhybris

# Bluetooth via Android binder HAL
Requires: bluebinder

# USB mode controller
Requires: usb-moded

# RF kill & device lock
Requires: rfkill
Requires: jolla-devicelock-daemon-encsfa

# For GPS
Requires: geoclue-provider-hybris-binder

# Fingerprint HAL (biometrics.fingerprint@2.2)
Requires: sailfish-fpd
Requires: sailfish-fpd-slave-binder

%description -n patterns-sailfish-device-adaptation-X01BD
Pattern with packages for X01BD HW Adaptation

%files -n patterns-sailfish-device-adaptation-X01BD
