// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design.Core

// Dragging away from the given mouse area starts a system drag with a picture of the element
Item {
    id: source
    required property MouseArea grip
    required property Item picture
    // Returns format names with their texts, given the press point
    required property var mimeData
    property int actions: Qt.CopyAction
    property point from
    property bool armed: false
    Connections {
        target: source.grip
        function onPressed(u) {
            source.from = Qt.point(u.x, u.y); source.armed = u.button === Qt.LeftButton
            // A mouse drag must not scroll the list around it, a finger still scrolls
            source.grip.preventStealing = u.source === Qt.MouseEventNotSynthesized
        }
        function onReleased() { source.armed = false }
        function onPositionChanged(u) {
            if (!source.armed || !source.grip.pressed || Math.abs(u.x - source.from.x) + Math.abs(u.y - source.from.y) < Application.styleHints.startDragDistance) return
            source.armed = false
            const hotSpot = source.grip.mapToItem(source.picture, source.from.x, source.from.y)
            source.picture.grabToImage(o => { if (source.grip.pressed) Controls.drag(source.grip, source.mimeData(hotSpot), o.image, hotSpot, source.actions) })
        }
    }
}
