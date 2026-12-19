import QtQuick 2.6
import Sailfish.Silica 1.0

Rectangle {
    id: card

    property color tintColor: Theme.overlayBackgroundColor
    property color borderTint: Theme.primaryColor
    property real fillAlpha: GlassStyle.cardOpacity
    property real sheenScale: 1.0
    property bool activeGlow: false

    radius: GlassStyle.enabled ? GlassStyle.cornerRadius : Theme.paddingSmall
    color: Qt.rgba(tintColor.r, tintColor.g, tintColor.b, fillAlpha)
    border.width: GlassStyle.enabled && GlassStyle.borderIntensity > 0.02
                  ? Math.max(1, Math.round(Theme.pixelRatio)) : 0
    border.color: activeGlow
                  ? Qt.rgba(Theme.highlightColor.r, Theme.highlightColor.g, Theme.highlightColor.b,
                            Math.min(0.85, 0.35 + 0.45 * GlassStyle.borderIntensity))
                  : Qt.rgba(borderTint.r, borderTint.g, borderTint.b, 0.24 * GlassStyle.borderIntensity)
    clip: true

    Rectangle {
        anchors.fill: parent
        radius: card.radius
        visible: GlassStyle.enabled && GlassStyle.borderIntensity > 0.02
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.rgba(\"#ffffff\", 0.16 * GlassStyle.borderIntensity * card.sheenScale) }
            GradientStop { position: 0.45; color: Theme.rgba(\"#ffffff\", 0.04 * GlassStyle.borderIntensity * card.sheenScale) }
            GradientStop { position: 1.0; color: Theme.rgba(\"#000000\", 0.12 * GlassStyle.borderIntensity * card.sheenScale) }
        }
    }
}
