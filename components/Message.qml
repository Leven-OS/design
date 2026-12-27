// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Message above content; errors stay until closed, notices disappear
Rectangle {
    id: message
    property string text
    property string action
    property var makeOne: null
    function error(t) { text = t; action = ""; makeOne = null; fadeTimer.stop() }
    function notify(t, actionTitle, work) { text = t; action = actionTitle || ""; makeOne = work || null; fadeTimer.restart() }
    function closeUp() { text = ""; fadeTimer.stop() }
    visible: text !== ""
    width: Math.min(parent.width - 2 * Tokens.space4, textLabel.implicitWidth + (action ? button.width + Tokens.space2 : 0) + cross.width + 2 * Tokens.space4)
    height: Math.max(Tokens.sizeTargetTouch, textLabel.height + 2 * Tokens.space3)
    radius: Tokens.radiusL
    color: Tokens.raised
    border { width: Tokens.frame; color: Tokens.margin }
    z: 20
    Accessible.role: Accessible.AlertMessage
    Accessible.name: text
    Timer { id: fadeTimer; interval: 7000; onTriggered: if (hover.hovered) restart(); else message.closeUp() }
    HoverHandler { id: hover }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    TextLabel {
        id: textLabel
        anchors { left: parent.left; right: message.action ? button.left : cross.left; leftMargin: Tokens.space4; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter }
        text: message.text; wrapMode: Text.Wrap
    }
    TextButton { id: button; visible: message.action !== ""; anchors { right: cross.left; verticalCenter: parent.verticalCenter } backdrop: "transparent"; hintLabel: message.action; onTapped: { const u = message.makeOne; message.closeUp(); if (u) u() } }
    IconButton { id: cross; anchors { right: parent.right; rightMargin: Tokens.space1; verticalCenter: parent.verticalCenter } character: "closeAction"; extent: 16; hintLabel: qsTr("Close message"); onTapped: message.closeUp() }
}
