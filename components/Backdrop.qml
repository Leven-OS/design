// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Effects
import Design

// Full-screen wallpaper with a blurred copy for the panels above it
Item {
    id: backdrop
    readonly property alias blurred: soft
    Rectangle { anchors.fill: parent; color: Tokens.underWallpaper }
    Item {
        id: scene
        anchors.fill: parent; clip: true
        Image { anchors.fill: parent; source: Tokens.wallpaper; fillMode: Image.PreserveAspectCrop }
    }
    Item {
        id: soft
        anchors.fill: parent; clip: true; visible: false
        ShaderEffectSource { id: tiny; anchors.fill: parent; sourceItem: scene; textureSize: Qt.size(480, 270); visible: false }
        MultiEffect { anchors { fill: parent; margins: -72 } source: tiny; autoPaddingEnabled: false; blurEnabled: true; blur: 1; blurMax: 64; blurMultiplier: 1; saturation: 0.12 }
    }
}
