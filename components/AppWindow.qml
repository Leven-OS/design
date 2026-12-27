// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import Design.Core

// Our app window, translucent; the decoration adds title bar, corners, shadow, resizing
Window {
    id: window
    default property alias contents: body.data
    color: "transparent"
    property int sidebar: 0
    // The strip may start below a row over the whole width
    property int sidebarTop: 0
    // Draws its own top row with WindowControls, the decoration keeps only corners and shadow
    property bool ownHeader: false
    readonly property int titleBar: ownHeader ? 0 : Tokens.sizeTitleBar

    // First-run size, later sizes are remembered automatically
    property size defaults: Qt.size(1000, 660)
    // Leave room for title bar, panel and gaps
    readonly property int maxHeight: Screen.height - titleBar - Tokens.panelDimension - 24
    // Wayland does not reveal a tiled window, detect by full or half height
    readonly property bool vacant: visibility === Window.Windowed && ![Screen.height, Screen.height - Tokens.panelDimension - Tokens.space].some(v =>
        Math.abs(height + titleBar - v + 2 * Tokens.space) < 5 || Math.abs(height + titleBar - (v - 3 * Tokens.space) / 2) < 5)
    property bool prepared: false
    function remember() { memory.stop(); if (vacant && width >= minimumWidth && height >= minimumHeight) WindowMemory.save(Qt.size(width, height)) }
    Component.onCompleted: { const v = WindowMemory.extent(defaults, Qt.size(minimumWidth, minimumHeight), Screen.height - maxHeight); width = v.width; height = v.height; prepared = true }
    Timer { id: memory; interval: 400; onTriggered: window.remember() }
    onClosing: if (memory.running) remember()
    // Shrink after scale increase; KWin confirms the old size first
    onMaxHeightChanged: if (prepared) shrink.restart()
    Timer { id: shrink; interval: 250; onTriggered: if (window.vacant && window.height > window.maxHeight) window.height = Math.max(window.minimumHeight, window.maxHeight) }

    onWidthChanged: { Qt.callLater(blur); if (prepared) memory.restart() }
    onHeightChanged: { Qt.callLater(blur); if (prepared) memory.restart() }
    onVisibleChanged: if (visible) Qt.callLater(blur)
    function blur() { if (visible) Glass.blur(window, Qt.rect(0, 0, width, height), 0, false) }

    Rectangle {
        anchors.fill: parent; anchors.leftMargin: window.sidebar; anchors.topMargin: window.sidebarTop
        color: Tokens.topSurface
    }
    Rectangle { visible: window.sidebarTop > 0; width: parent.width; height: window.sidebarTop; color: Tokens.topSurface }
    Rectangle { visible: window.sidebar > 0; y: window.sidebarTop; width: window.sidebar; height: parent.height - y; color: window.active ? Tokens.sidebarSurface : Tokens.sidebar }
    Item { id: body; anchors.fill: parent }
    // Background window dims, the title bar is dimmed by decoration/decoration.cpp
    Rectangle { anchors.fill: parent; z: 900; color: Tokens.shadow; opacity: window.active ? 0 : Tokens.depthScrim; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: Tokens.durationSmall } } }

    property Item tooltipAt: null
    function tooltip(element) { card.visible = false; tooltipAt = element; if (element) delay.restart(); else delay.stop() }
    Timer {
        id: delay; interval: 600
        onTriggered: {
            if (!window.tooltipAt) return
            const p = window.tooltipAt.mapToItem(window.contentItem, window.tooltipAt.width / 2, window.tooltipAt.height)
            card.x = Math.max(4, Math.min(window.width - card.width - 4, Math.round(p.x - card.width / 2)))
            card.y = p.y + 4 + card.height > window.height ? p.y - window.tooltipAt.height - card.height - 4 : p.y + 4
            card.visible = true
        }
    }
    Rectangle {
        id: card
        visible: false; z: 1000
        width: textLabel.width + 2 * Tokens.space2; height: textLabel.height + 2 * Tokens.space1
        radius: Tokens.radiusS; color: Tokens.raised
        TextLabel { id: textLabel; anchors.centerIn: parent; styleName: "male"; color: Tokens.text; text: window.tooltipAt ? window.tooltipAt.hintLabel : "" }
    }
}
