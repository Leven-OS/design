// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// User picture, or initial letter
Item {
    id: avatar
    property string picture
    property string name
    property int extent: 32
    width: extent; height: extent
    Rectangle {
        visible: photo.status !== Image.Ready
        anchors.fill: parent; radius: Tokens.radiusM; color: Tokens.accent
        TextLabel { anchors.centerIn: parent; text: avatar.name.charAt(0).toUpperCase(); styleName: "headline"; color: Tokens.dark ? Tokens.shadow : Tokens.fillText; font.pixelSize: avatar.extent > 60 ? Tokens.fontLarge : avatar.extent > 40 ? Tokens.fontHeading : Tokens.fontText }
    }
    Cutout {
        visible: photo.status === Image.Ready; anchors.fill: parent
        Image { id: photo; anchors.fill: parent; source: avatar.picture; sourceSize: Qt.size(avatar.extent * 2, avatar.extent * 2); fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
}
