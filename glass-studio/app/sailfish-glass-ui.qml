// Copyright (c) 2026 Ajay Sinha
// SPDX-License-Identifier: MIT

import QtQuick 2.6
import Sailfish.Silica 1.0

ApplicationWindow {
    initialPage: Component { GlassControlPage {} }
    cover: Qt.resolvedUrl("CoverPage.qml")
    allowedOrientations: defaultAllowedOrientations
}
