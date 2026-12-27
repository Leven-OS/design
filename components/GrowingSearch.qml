// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Magnifier that grows into a field to the left over its neighbours, nothing else moves
Item {
    id: search
    property alias text: pole.text
    property string hint
    property int breadth: 280
    property bool opened: false
    // Neighbours covered by the field fade with this
    readonly property real progress: breadth > width ? (pole.width - width) / (breadth - width) : 0
    width: Tokens.sizeControl; height: Tokens.sizeControl; z: 3
    function open_up() { opened = true; pole.takeFocus() }
    function closeUp() { if (!opened) return; opened = false; text = ""; button.forceActiveFocus() }
    IconButton { id: button; anchors.fill: parent; visible: !pole.visible; character: "searchField"; hintLabel: search.hint; onTapped: search.open_up() }
    Field {
        id: pole
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: search.opened ? search.breadth : search.width
        visible: search.opened || width > search.width
        clip: true; character: "searchField"; hint: width > 160 ? search.hint : ""; readerLabel: search.hint
        input.anchors.rightMargin: Tokens.sizeControl
        onCancelled: search.closeUp()
        Behavior on width { NumberAnimation { duration: Tokens.reduceMotion ? 0 : search.opened ? Tokens.durationMedium : Tokens.durationSmall; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve } }
        IconButton { anchors { right: parent.right; verticalCenter: parent.verticalCenter } opacity: search.progress; character: "closeAction"; extent: 16; hintLabel: qsTr("Close search"); onTapped: search.closeUp() }
    }
}
