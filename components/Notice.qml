// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// In-page message, errors stay until closed
Item {
    id: notice
    property string text
    // error, warning, success, info
    property string kind: "error"
    property bool closable: true
    default property alias buttonList: series.data
    signal closed()
    readonly property color tint: kind === "error" ? Tokens.error : kind === "warning" ? Tokens.warning : kind === "success" ? Tokens.success : Tokens.text
    visible: text !== ""
    width: parent ? parent.width : 0
    height: visible ? card.height + 2 * Tokens.space2 : 0
    Accessible.role: Accessible.AlertMessage
    Accessible.name: text
    onVisibleChanged: if (visible) Qt.callLater(revealFocused)
    onTextChanged: if (visible) Qt.callLater(revealFocused)
    function revealFocused() { for (let p = parent; p; p = p.parent) if (p.reveal) return p.reveal(notice) }
    Rectangle {
        id: card
        y: Tokens.space2; width: parent.width
        height: Math.max(Tokens.sizeTargetTouch, textLabel.implicitHeight + 2 * Tokens.space3, series.height + 2 * Tokens.space1)
        radius: Tokens.radiusM; color: Tokens.raised
        border { width: Tokens.frame; color: Tokens.margin }
        Character { x: Tokens.space3; anchors.verticalCenter: parent.verticalCenter; name: notice.kind === "success" ? "checkmark" : notice.kind === "info" ? "info" : "warnings"; tint: notice.tint }
        TextLabel { id: textLabel; anchors { left: parent.left; leftMargin: 44; right: series.left; rightMargin: Tokens.space3; verticalCenter: parent.verticalCenter } text: notice.text; wrapMode: Text.WordWrap }
        Row { id: series; anchors { right: cross.left; rightMargin: cross.visible ? 0 : Tokens.space1; verticalCenter: parent.verticalCenter } spacing: Tokens.space1 }
        IconButton {
            id: cross
            visible: notice.closable
            anchors { right: parent.right; rightMargin: visible ? 4 : 0; verticalCenter: parent.verticalCenter }
            width: visible ? Tokens.sizeControl : 0
            character: "closeAction"; extent: 16; hintLabel: qsTr("Close message")
            onTapped: notice.closed()
        }
    }
}
