// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

// Ticking something off or choosing several; for a setting that applies at once use Switcher
import QtQuick
import Design
import Design.Core

Item {
    id: element
    property bool checked: false
    property string hintLabel
    signal toggled(bool yes)
    width: 24; height: 24
    activeFocusOnTab: true
    opacity: enabled ? 1 : 0.45
    Accessible.role: Accessible.CheckBox
    Accessible.name: hintLabel
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.onToggleAction: toggled(!checked)
    Accessible.onPressAction: toggled(!checked)
    Keys.onSpacePressed: toggled(!checked)
    Keys.onReturnPressed: toggled(!checked)

    Rectangle {
        id: box
        anchors.fill: parent; radius: Math.min(Tokens.radiusM, width / 3)
        color: element.checked ? Tokens.fill : mouse.containsMouse ? Tokens.hover : "transparent"
        border { width: element.checked ? Tokens.frame : 2; color: element.checked ? Tokens.margin : Tokens.fieldMargin }
        Behavior on color { ColorAnimation { duration: Tokens.durationInstant } }
        Character { anchors.centerIn: parent; visible: element.checked; name: "checkmark"; extent: 16; stroke: 2.4; tint: Tokens.fillText }
    }
    Rectangle {
        visible: element.activeFocus && Controls.byKeyboard
        anchors { fill: parent; margins: -Tokens.focusGap - Tokens.focusWidth }
        radius: box.radius + 2; color: "transparent"
        border { width: Tokens.focusWidth; color: Tokens.accent }
    }
    MouseArea { id: mouse; hoverEnabled: true; anchors { fill: parent; margins: -(Tokens.sizeTargetTouch - element.height) / 2 } onClicked: element.toggled(!element.checked) }
}
