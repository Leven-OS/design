// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import Design.Core

Item {
    id: element
    property bool is_on: false
    property string hintLabel
    signal toggled(bool yes)
    width: Tokens.sizeSwitcherWidth; height: Tokens.sizeSwitcherHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: hintLabel
    Accessible.checkable: true
    Accessible.checked: is_on
    Accessible.onToggleAction: toggled(!is_on)
    Accessible.onPressAction: toggled(!is_on)
    Keys.onSpacePressed: toggled(!is_on)
    Keys.onReturnPressed: toggled(!is_on)

    Rectangle {
        id: travel
        anchors.fill: parent; radius: Math.min(Tokens.radiusM, height / 2)
        color: element.is_on ? Tokens.is_on : Tokens.is_active
        border { width: Tokens.frame; color: Tokens.margin }
        Behavior on color { ColorAnimation { duration: Tokens.durationSmall } }
        Rectangle {
            width: parent.height - 6; height: width; radius: Math.min(Tokens.radiusM, width / 2)
            y: 3; x: element.is_on ? parent.width - width - 3 : 3
            color: element.is_on ? Tokens.fillText : Tokens.text
            Behavior on x { NumberAnimation { duration: Tokens.durationSmall; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve } }
        }
    }
    Rectangle {
        visible: element.activeFocus && Controls.byKeyboard
        anchors { fill: parent; margins: -Tokens.focusGap - Tokens.focusWidth }
        radius: travel.radius + 2; color: "transparent"
        border { width: Tokens.focusWidth; color: Tokens.accent }
    }
    MouseArea { anchors { fill: parent; margins: -(Tokens.sizeTargetTouch - Tokens.sizeSwitcherHeight) / 2 } onClicked: element.toggled(!element.is_on) }
}
