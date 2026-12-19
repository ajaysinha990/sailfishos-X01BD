%package -n patterns-sailfish-device-configuration-X01BD
Summary: Jolla Configuration X01BD
Requires: patterns-sailfish-device-configuration-common-X01BD
Requires: patterns-sailfish-device-adaptation-X01BD

# For devices with cellular modem:
Requires: patterns-sailfish-cellular-apps

# Dual-SIM support (X01BD is DSDS)
Requires: jolla-settings-networking-multisim

# Early stages of porting benefit from these:
Requires: patterns-sailfish-device-tools

Requires: sailfish-content-graphics-z%{icon_res}

# 3rd party accounts
Requires: jolla-settings-accounts-extensions-3rd-party-all

# Required for Jolla Store Access
Requires: patterns-sailfish-consumer-generic

# For Mozilla location services (online)
Requires: geoclue-provider-mlsdb

# Devices with 2G or more memory
Requires: mapplauncherd-booster-silica-qt5-media

%description -n patterns-sailfish-device-configuration-X01BD
Pattern with packages for X01BD configurations

%files -n patterns-sailfish-device-configuration-X01BD
