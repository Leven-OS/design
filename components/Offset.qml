// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Scrollbar; only reports position, the content holds it
Item {
    id: toolRow
    property bool vertical: true
    property real place: 0
    property real total: 1
    property real window: 1
    signal to(real place)
    readonly property real len: vertical ? height : width
    readonly property real span: Math.max(1, total - window)
    readonly property real thumb: Math.max(Tokens.sizeControl, len * Math.min(1, window / Math.max(1, total)))
    readonly property real spot: Math.max(0, Math.min(1, place / span)) * (len - thumb)
    readonly property bool holds: mouse.pressed
    visible: total > window + 1
    implicitWidth: Tokens.space3; implicitHeight: Tokens.space3
    Rectangle {
        readonly property int thickness: mouse.containsMouse || mouse.pressed ? 8 : 6
        x: toolRow.vertical ? toolRow.width - thickness - 2 : toolRow.spot + 2
        y: toolRow.vertical ? toolRow.spot + 2 : toolRow.height - thickness - 2
        width: toolRow.vertical ? thickness : toolRow.thumb - 4
        height: toolRow.vertical ? toolRow.thumb - 4 : thickness
        radius: thickness / 2
        color: Tokens.text2
        opacity: mouse.pressed ? 0.8 : mouse.containsMouse ? 0.6 : 0.3
    }
    MouseArea {
        id: mouse
        property real grabbed: 0
        anchors.fill: parent
        hoverEnabled: true; preventStealing: true
        function kde(u) { return toolRow.vertical ? u.y : u.x }
        function offset(u) { toolRow.to((kde(u) - grabbed) / Math.max(1, toolRow.len - toolRow.thumb) * toolRow.span) }
        onPressed: u => {
            const p = kde(u)
            grabbed = p >= toolRow.spot && p <= toolRow.spot + toolRow.thumb ? p - toolRow.spot : toolRow.thumb / 2
            offset(u)
        }
        onPositionChanged: u => { if (pressed) offset(u) }
        onWheel: u => u.accepted = false
    }
}
