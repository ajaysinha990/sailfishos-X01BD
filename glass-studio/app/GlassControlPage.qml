import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Glass 1.0
import Nemo.Configuration 1.0
import Nemo.Notifications 1.0

Page {
    id: page

    allowedOrientations: Orientation.All

    ConfigurationValue { id: cfgEnabled; key: \"/desktop/lipstick-jolla-home/glass/enabled\"; defaultValue: true }
    ConfigurationValue { id: cfgBackdrop; key: \"/desktop/lipstick-jolla-home/glass/backdrop_opacity\"; defaultValue: 0.62 }
    ConfigurationValue { id: cfgCard; key: \"/desktop/lipstick-jolla-home/glass/card_opacity\"; defaultValue: 0.56 }
    ConfigurationValue { id: cfgBlur; key: \"/desktop/lipstick-jolla-home/glass/blur_strength\"; defaultValue: 1.0 }
    ConfigurationValue { id: cfgBorder; key: \"/desktop/lipstick-jolla-home/glass/border_intensity\"; defaultValue: 0.72 }
    ConfigurationValue { id: cfgRadius; key: \"/desktop/lipstick-jolla-home/glass/corner_radius\"; defaultValue: 22.0 }

    Notification {
        id: testNotif
        appName: \"Glass Studio\"
        summary: \"Frosted Glass Active\"
        body: \"Opacity \" + Math.round(cfgBackdrop.value * 100) + \"% · Blur \" + Math.round(cfgBlur.value * 100) + \"%\"
        previewSummary: summary
        previewBody: body
        icon: \"image://theme/icon-m-display\"
    }

    function applyPreset(en, bd, cd, bl, br, rd) {
        cfgEnabled.value = en
        cfgBackdrop.value = bd
        cfgCard.value = cd
        cfgBlur.value = bl
        cfgBorder.value = br
        cfgRadius.value = rd
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: contentCol.height + Theme.paddingLarge

        PullDownMenu {
            MenuItem {
                text: \"Send Test Notification\"
                onClicked: testNotif.publish()
            }
            MenuItem {
                text: \"Reset Modern Defaults\"
                onClicked: applyPreset(true, 0.62, 0.56, 1.0, 0.72, 22.0)
            }
        }

        Column {
            id: contentCol
            width: parent.width
            spacing: Theme.paddingSmall

            PageHeader {
                title: \"Glass Studio\"
                description: \"Live UI Frosted Glass & Blur\"
            }

            // Live Interactive Preview
            Item {
                width: parent.width - 2 * Theme.horizontalPageMargin
                height: Theme.itemSizeHuge * 1.45
                anchors.horizontalCenter: parent.horizontalCenter

                Rectangle {
                    id: previewWallpaper
                    anchors.fill: parent
                    radius: Math.max(Theme.paddingMedium, GlassStyle.enabled ? GlassStyle.cornerRadius : Theme.paddingSmall)
                    clip: true
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.tint(\"#1B2A4A\", Theme.rgba(Theme.highlightColor, 0.45)) }
                        GradientStop { position: 0.55; color: Qt.tint(\"#2E1E4E\", Theme.rgba(Theme.secondaryHighlightColor, 0.35)) }
                        GradientStop { position: 1.0; color: \"#0F1726\" }
                    }

                    // Decorative ambient orbs behind glass
                    Rectangle {
                        width: parent.height * 0.85
                        height: width
                        radius: width / 2
                        x: -width * 0.15
                        y: -height * 0.25
                        color: Theme.rgba(Theme.highlightColor, 0.65)
                    }
                    Rectangle {
                        width: parent.height * 0.75
                        height: width
                        radius: width / 2
                        anchors.right: parent.right
                        anchors.rightMargin: -width * 0.1
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: -height * 0.2
                        color: Theme.rgba(\"#FF6B4A\", 0.48)
                    }

                    // Backdrop frost layer preview
                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: GlassStyle.enabled
                               ? Theme.rgba(Theme.overlayBackgroundColor, GlassStyle.backdropOpacity * 0.75)
                               : Theme.rgba(Theme.overlayBackgroundColor, 0.65)
                    }

                    Column {
                        anchors {
                            fill: parent
                            margins: Theme.paddingMedium
                        }
                        spacing: Theme.paddingSmall

                        // Preview Volume Pill
                        GlassCard {
                            width: parent.width
                            height: Theme.itemSizeExtraSmall * 0.68
                            fillAlpha: GlassStyle.enabled ? GlassStyle.backdropOpacity * 0.72 : 0.75
                            tintColor: Theme.overlayBackgroundColor

                            Rectangle {
                                width: parent.width * 0.68
                                height: parent.height - 4
                                y: 2
                                x: 2
                                radius: Math.max(4, parent.radius - 2)
                                color: Qt.rgba(Theme.highlightColor.r, Theme.highlightColor.g, Theme.highlightColor.b,
                                               GlassStyle.enabled ? GlassStyle.cardOpacity : 0.85)
                                border.width: GlassStyle.enabled && GlassStyle.borderIntensity > 0.02 ? 1 : 0
                                border.color: Theme.rgba(Theme.highlightColor, Math.min(0.95, 0.35 + 0.55 * GlassStyle.borderIntensity))
                            }

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                x: Theme.paddingMedium
                                text: \"Media Volume  68%\"
                                font.pixelSize: Theme.fontSizeTiny
                                color: Theme.primaryColor
                            }
                        }

                        // Preview Notification Card + Toggle Pills
                        Row {
                            width: parent.width
                            height: parent.height - Theme.itemSizeExtraSmall * 0.68 - Theme.paddingSmall
                            spacing: Theme.paddingSmall

                            GlassCard {
                                width: parent.width - toggleBox.width - Theme.paddingSmall
                                height: parent.height
                                fillAlpha: GlassStyle.enabled ? GlassStyle.cardOpacity * 0.76 : 0.65
                                activeGlow: true

                                Column {
                                    anchors {
                                        verticalCenter: parent.verticalCenter
                                        left: parent.left
                                        right: parent.right
                                        margins: Theme.paddingMedium
                                    }
                                    Label {
                                        text: \"Notifications\"
                                        font.pixelSize: Theme.fontSizeExtraSmall
                                        font.bold: true
                                        color: Theme.highlightColor
                                    }
                                    Label {
                                        width: parent.width
                                        text: \"Frosted cards & live blur\"
                                        font.pixelSize: Theme.fontSizeTiny
                                        truncationMode: TruncationMode.Fade
                                        color: Theme.primaryColor
                                    }
                                }
                            }

                            GlassCard {
                                id: toggleBox
                                width: height
                                height: parent.height
                                tintColor: Theme.highlightColor
                                fillAlpha: GlassStyle.enabled ? Math.min(0.88, GlassStyle.cardOpacity * 0.90) : 0.5
                                activeGlow: true
                                radius: GlassStyle.enabled
                                        ? Math.min(width / 2, Math.max(Theme.paddingMedium, GlassStyle.cornerRadius * 0.75))
                                        : width / 2

                                Image {
                                    anchors.centerIn: parent
                                    source: \"image://theme/icon-m-wlan?\" + Theme.primaryColor
                                    width: Theme.iconSizeSmall
                                    height: Theme.iconSizeSmall
                                }
                            }
                        }
                    }
                }
            }

            TextSwitch {
                id: enabledSwitch
                text: \"Modern Frosted Glass UI\"
                description: \"Applies live frosted glass, rounded cards, and specular borders across Volume, Top Menu, Switcher, and Notification Panel\"
                checked: cfgEnabled.value
                onClicked: cfgEnabled.value = checked
                Connections {
                    target: cfgEnabled
                    onValueChanged: enabledSwitch.checked = cfgEnabled.value
                }
            }

            SectionHeader { text: \"Presets\" }

            Grid {
                width: parent.width - 2 * Theme.horizontalPageMargin
                anchors.horizontalCenter: parent.horizontalCenter
                columns: 2
                columnSpacing: Theme.paddingMedium
                rowSpacing: Theme.paddingSmall

                Button {
                    width: (parent.width - parent.columnSpacing) / 2
                    text: \"Frosted\"
                    onClicked: applyPreset(true, 0.62, 0.56, 1.0, 0.72, 22.0)
                }
                Button {
                    width: (parent.width - parent.columnSpacing) / 2
                    text: \"Deep Matte\"
                    onClicked: applyPreset(true, 0.78, 0.70, 1.25, 0.80, 22.0)
                }
                Button {
                    width: (parent.width - parent.columnSpacing) / 2
                    text: \"Airy Glass\"
                    onClicked: applyPreset(true, 0.42, 0.40, 0.90, 0.65, 26.0)
                }
                Button {
                    width: (parent.width - parent.columnSpacing) / 2
                    text: \"Classic UI\"
                    onClicked: cfgEnabled.value = false
                }
            }

            SectionHeader { text: \"Frosted Glass Controls\" }

            Slider {
                id: backdropSlider
                width: parent.width
                label: \"Backdrop Frosted Opacity\"
                minimumValue: 0.15
                maximumValue: 0.92
                stepSize: 0.01
                valueText: Math.round(sliderValue * 100) + \"%\"
                Component.onCompleted: value = cfgBackdrop.value
                onSliderValueChanged: if (pressed) cfgBackdrop.value = Math.round(sliderValue * 100) / 100
                onValueChanged: if (Math.abs(value - cfgBackdrop.value) > 0.005) cfgBackdrop.value = Math.round(value * 100) / 100
                Connections {
                    target: cfgBackdrop
                    onValueChanged: if (!backdropSlider.pressed) backdropSlider.value = cfgBackdrop.value
                }
            }

            Slider {
                id: cardSlider
                width: parent.width
                label: \"Slider & Card Glass Opacity\"
                minimumValue: 0.15
                maximumValue: 0.92
                stepSize: 0.01
                valueText: Math.round(sliderValue * 100) + \"%\"
                Component.onCompleted: value = cfgCard.value
                onSliderValueChanged: if (pressed) cfgCard.value = Math.round(sliderValue * 100) / 100
                onValueChanged: if (Math.abs(value - cfgCard.value) > 0.005) cfgCard.value = Math.round(value * 100) / 100
                Connections {
                    target: cfgCard
                    onValueChanged: if (!cardSlider.pressed) cardSlider.value = cfgCard.value
                }
            }

            Slider {
                id: blurSlider
                width: parent.width
                label: \"Blur Strength\"
                minimumValue: 0.30
                maximumValue: 1.50
                stepSize: 0.05
                valueText: Math.round(sliderValue * 100) + \"%\"
                Component.onCompleted: value = cfgBlur.value
                onSliderValueChanged: if (pressed) cfgBlur.value = Math.round(sliderValue * 100) / 100
                onValueChanged: if (Math.abs(value - cfgBlur.value) > 0.01) cfgBlur.value = Math.round(value * 100) / 100
                Connections {
                    target: cfgBlur
                    onValueChanged: if (!blurSlider.pressed) blurSlider.value = cfgBlur.value
                }
            }

            Slider {
                id: borderSlider
                width: parent.width
                label: \"Glass Edge & Highlight\"
                minimumValue: 0.0
                maximumValue: 1.0
                stepSize: 0.02
                valueText: Math.round(sliderValue * 100) + \"%\"
                Component.onCompleted: value = cfgBorder.value
                onSliderValueChanged: if (pressed) cfgBorder.value = Math.round(sliderValue * 100) / 100
                onValueChanged: if (Math.abs(value - cfgBorder.value) > 0.005) cfgBorder.value = Math.round(value * 100) / 100
                Connections {
                    target: cfgBorder
                    onValueChanged: if (!borderSlider.pressed) borderSlider.value = cfgBorder.value
                }
            }

            Slider {
                id: radiusSlider
                width: parent.width
                label: \"Corner Roundness\"
                minimumValue: 6
                maximumValue: 36
                stepSize: 1
                valueText: Math.round(sliderValue) + \" px\"
                Component.onCompleted: value = cfgRadius.value
                onSliderValueChanged: if (pressed) cfgRadius.value = Math.round(sliderValue)
                onValueChanged: if (Math.abs(value - cfgRadius.value) > 0.5) cfgRadius.value = Math.round(value)
                Connections {
                    target: cfgRadius
                    onValueChanged: if (!radiusSlider.pressed) radiusSlider.value = cfgRadius.value
                }
            }

            Item { width: 1; height: Theme.paddingMedium }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                preferredWidth: Theme.buttonWidthLarge
                text: \"Test Notification Banner\"
                onClicked: testNotif.publish()
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
                text: \"Tip: Press hardware Volume +/- or swipe down from the top / right edge while tuning sliders to preview changes live.\"
            }
        }
    }
}
