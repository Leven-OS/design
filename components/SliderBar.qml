// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import Design.Core

// Slider with a default value mark; only reports the value
Item {
    id: element
    property int least: 0
    property int most: 100
    property int step: 1
    property int defaults: least
    // No mark where a default makes no sense (volume)
    property bool withoutDefault: false
    property int value: least
    property string hintLabel
    signal change(int value)
    readonly property real ratio: (value - least) / (most - least)
    height: Tokens.sizeControl
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: hintLabel
    readonly property int minimumValue: least
    readonly property int maximumValue: most
    readonly property int stepSize: step
    Accessible.onIncreaseAction: apply(value + step)
    Accessible.onDecreaseAction: apply(value - step)
    function apply(h) {
        const v = Math.max(least, Math.min(most, least + Math.round((h - least) / step) * step))
        if (v !== value) change(v)
    }
    Keys.onPressed: u => {
        if (u.key === Qt.Key_Left) { apply(value - step); u.accepted = true }
        else if (u.key === Qt.Key_Right) { apply(value + step); u.accepted = true }
        else if (u.key === Qt.Key_Home) { apply(least); u.accepted = true }
        else if (u.key === Qt.Key_End) { apply(most); u.accepted = true }
    }

    Item {
        id: travel
        anchors { left: parent.left; right: parent.right; leftMargin: thumb.width / 2; rightMargin: thumb.width / 2; verticalCenter: parent.verticalCenter }
        Rectangle { visible: !element.withoutDefault; x: (element.defaults - element.least) / (element.most - element.least) * travel.width - 1; y: -8; width: 2; height: 16; radius: 1; color: Tokens.fieldMargin }
        Rectangle { y: -1.5 - Tokens.frame; width: parent.width; height: 3 + 2 * Tokens.frame; radius: height / 2; color: Tokens.is_active; border { width: Tokens.frame; color: Tokens.margin } }
        Rectangle { y: -1.5; width: element.ratio * parent.width; height: 3; radius: 1.5; color: Tokens.accent }
    }
    Rectangle {
        id: thumb
        width: 14; height: width; radius: width / 2
        x: element.ratio * travel.width; anchors.verticalCenter: parent.verticalCenter
        color: Tokens.text
        scale: mouse.pressed ? 1.15 : 1
        Behavior on scale { NumberAnimation { duration: Tokens.durationInstant } }
        Rectangle {
            visible: element.activeFocus && Controls.byKeyboard
            anchors { fill: parent; margins: -Tokens.focusGap - Tokens.focusWidth }
            radius: parent.radius; color: "transparent"
            border { width: Tokens.focusWidth; color: Tokens.accent }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        preventStealing: true
        function based_on(x) { element.apply(element.least + (x - thumb.width / 2) / travel.width * (element.most - element.least)) }
        onPressed: u => { element.forceActiveFocus(); based_on(u.x) }
        onPositionChanged: u => based_on(u.x)
    }
}
