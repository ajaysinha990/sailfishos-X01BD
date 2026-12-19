%define device X01BD
%define vendor asus

%define vendor_pretty Asus
%define device_pretty Zenfone Max Pro M2

%define droid_target_aarch64 1
%define lunch_device lineage_X01BD
%define device_variant -userdebug
%define installable_zip 1

%define android_config \
#define WANT_ADRENO_QUIRKS 1 \
%{nil}

%define straggler_files \
/bugreports \
/d \
/persist \
/product \
/sdcard \
/system_ext \
/verity_key \
%{nil}

%include rpm/dhd/droid-hal-device.inc
