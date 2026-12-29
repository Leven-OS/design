// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import Design.Core

// The only clickable control: idle, hover, press, selected, primary, keyboard focus
Item {
    id: element
    property bool chosen: false
    property bool main: false
    // Selected is neutral; color means turned on or checked
    property bool quiet: false
    property bool bookmark: false
    readonly property bool overChosen: mouse.containsMouse || activeFocus
    property color backdrop: "transparent"
    property string hintLabel
    property bool tooltip: false
    readonly property alias isHovered: mouse.containsMouse
    readonly property bool tooltipPending: tooltip && mouse.containsMouse && !mouse.pressed && hintLabel !== ""
    onTooltipPendingChanged: { const w = Window.window; if (w && w.tooltip) w.tooltip(tooltipPending ? element : null) }
    property int corner: Tokens.radiusM
    property int leftRadius: corner
    property int rightRadius: corner
    property int inset: 0
    property int overhangLeft: 0
    property int overhangBottom: 0
    property int overhangAbove: 0
    default property alias contents: innerContent.data
    // Set to let the button be dragged out as this data
    property var dragData: null
    signal tapped()
    signal middle()
    signal rightClick(real x, real y)
    signal wheelTurn(int o)

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: hintLabel
    Accessible.onPressAction: tapped()
    Keys.onReturnPressed: tapped()
    Keys.onEnterPressed: tapped()
    Keys.onSpacePressed: tapped()

    Rectangle {
        anchors { fill: parent; margins: element.inset }
        radius: element.corner; topLeftRadius: element.leftRadius; bottomLeftRadius: element.leftRadius; topRightRadius: element.rightRadius; bottomRightRadius: element.rightRadius
        color: element.main ? Tokens.fill : element.chosen ? (element.quiet ? Tokens.is_active : Tokens.chosenCount) : element.backdrop
        border { width: color.a > 0 ? Tokens.frame : 0; color: Tokens.margin }
        Rectangle {
            anchors.fill: parent; radius: element.corner; topLeftRadius: element.leftRadius; bottomLeftRadius: element.leftRadius; topRightRadius: element.rightRadius; bottomRightRadius: element.rightRadius
            color: element.main || element.chosen && !element.quiet ? Tokens.greenHover : mouse.pressed ? Tokens.keystroke : Tokens.hover
            opacity: mouse.containsMouse || mouse.pressed ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Tokens.durationInstant } }
        }
    }
    Rectangle {
        visible: element.activeFocus && Controls.byKeyboard
        anchors { fill: parent; margins: element.inset + 1 }
        radius: element.corner; color: "transparent"
        border { width: Tokens.focusWidth; color: Tokens.accent }
    }
    MouseArea {
        id: mouse
        anchors { fill: parent; leftMargin: -element.overhangLeft; bottomMargin: -element.overhangBottom; topMargin: -element.overhangAbove }
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onWheel: u => { if (u.angleDelta.y !== 0) element.wheelTurn(u.angleDelta.y > 0 ? 1 : -1); u.accepted = false }
        onClicked: u => u.button === Qt.LeftButton ? element.tapped() : u.button === Qt.MiddleButton ? element.middle() : element.rightClick(u.x, u.y)
        Loader { active: element.dragData !== null; sourceComponent: DragSource { grip: mouse; picture: element; mimeData: () => element.dragData } }
    }
    // Above the click area so a button inside a button works
    Item { id: innerContent; anchors.fill: parent }
}
