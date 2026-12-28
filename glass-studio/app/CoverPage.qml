// Copyright (c) 2026 Ajay Sinha
// SPDX-License-Identifier: MIT

import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Glass 1.0

CoverBackground {
    Column {
        anchors.centerIn: parent
        width: parent.width - 2 * Theme.paddingLarge
        spacing: Theme.paddingMedium

        GlassCard {
            width: Theme.iconSizeLarge
            height: Theme.iconSizeLarge
            anchors.horizontalCenter: parent.horizontalCenter
            activeGlow: true
            Image {
                anchors.centerIn: parent
                source: "image://theme/icon-m-display?" + Theme.primaryColor
            }
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Glass Studio"
            font.pixelSize: Theme.fontSizeMedium
            color: Theme.highlightColor
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: GlassStyle.enabled
                  ? Math.round(GlassStyle.backdropOpacity * 100) + "% · Blur " + Math.round(GlassStyle.blurStrength * 100) + "%"
                  : "Classic UI"
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.primaryColor
        }
    }
}
