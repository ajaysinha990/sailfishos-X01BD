// Copyright (c) 2026 Ajay Sinha
// SPDX-License-Identifier: MIT

pragma Singleton
import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0

QtObject {
    id: style

    readonly property bool enabled: cfgEnabled.value
    readonly property real backdropOpacity: Math.max(0.15, Math.min(0.92, cfgBackdropOpacity.value))
    readonly property real cardOpacity: Math.max(0.15, Math.min(0.92, cfgCardOpacity.value))
    readonly property real blurStrength: Math.max(0.30, Math.min(1.50, cfgBlurStrength.value))
    readonly property real borderIntensity: Math.max(0.0, Math.min(1.0, cfgBorderIntensity.value))
    readonly property real cornerRadius: Math.max(6.0, Math.min(36.0, cfgCornerRadius.value))

    readonly property color glassSurfaceColor: Theme.rgba(Theme.overlayBackgroundColor, backdropOpacity)
    readonly property color glassCardColor: Theme.rgba(Theme.highlightDimmerColor, cardOpacity)
    readonly property color glassBorderColor: Theme.rgba(Theme.primaryColor, 0.22 * borderIntensity)

    property ConfigurationValue cfgEnabled: ConfigurationValue {
        key: "/desktop/lipstick-jolla-home/glass/enabled"
        defaultValue: true
    }
    property ConfigurationValue cfgBackdropOpacity: ConfigurationValue {
        key: "/desktop/lipstick-jolla-home/glass/backdrop_opacity"
        defaultValue: 0.62
    }
    property ConfigurationValue cfgCardOpacity: ConfigurationValue {
        key: "/desktop/lipstick-jolla-home/glass/card_opacity"
        defaultValue: 0.56
    }
    property ConfigurationValue cfgBlurStrength: ConfigurationValue {
        key: "/desktop/lipstick-jolla-home/glass/blur_strength"
        defaultValue: 1.0
    }
    property ConfigurationValue cfgBorderIntensity: ConfigurationValue {
        key: "/desktop/lipstick-jolla-home/glass/border_intensity"
        defaultValue: 0.72
    }
    property ConfigurationValue cfgCornerRadius: ConfigurationValue {
        key: "/desktop/lipstick-jolla-home/glass/corner_radius"
        defaultValue: 22.0
    }
}
