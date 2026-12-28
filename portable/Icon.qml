// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// Outside Leven OS there are no icon sets, only pictures given by their address
Image {
    property var sourceRef
    property int extent: 28
    property bool againstDark: false
    source: /^(file|qrc|data):/.test(String(sourceRef || "")) ? sourceRef : ""
    width: extent; height: extent
    sourceSize: Qt.size(extent, extent)
    fillMode: Image.PreserveAspectFit
}
