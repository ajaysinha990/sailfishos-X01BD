%define device X01BD
%define vendor asus

%define vendor_pretty Asus
%define device_pretty Zenfone Max Pro M2

# Community HW adaptations need this
%define community_adaptation 1

# Android 11 HAL base (enables sparse-11 overlay: gbinder ApiLevel=30, etc.)
%define android_version_major 11

# X01BD display: 1080x2280 @ 6.26" (~403 ppi)
%define pixel_ratio 1.75

%include droid-configs-device/droid-configs.inc
%include patterns/patterns-sailfish-device-adaptation-X01BD.inc
%include patterns/patterns-sailfish-device-configuration-X01BD.inc
