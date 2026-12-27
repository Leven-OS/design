// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Base of each question and small form: dimmed window, card, content, buttons
Item {
    id: sheetColor
    property string headline
    property string text
    property int breadth: 460
    default property alias contents: column.data
    property alias buttonList: series.data
    Rectangle { anchors.fill: parent; color: Qt.alpha(Tokens.shadow, 0.55) }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; hoverEnabled: true; onWheel: u => u.accepted = true }
    Rectangle {
        anchors.centerIn: parent
        width: Math.min(sheetColor.breadth, parent.width - 2 * Tokens.space4)
        height: Math.min(parent.height - 2 * Tokens.space4, head.height + column.height + footer.height)
        radius: Tokens.radiusM; color: Tokens.raised
        border { width: Tokens.frame; color: Tokens.margin }
        Accessible.role: Accessible.Dialog
        Accessible.name: sheetColor.headline
        Column {
            id: head
            x: Tokens.space5; width: parent.width - 2 * x
            topPadding: Tokens.space5; bottomPadding: Tokens.space4; spacing: Tokens.space2
            TextLabel { styleName: "headline"; text: sheetColor.headline; width: parent.width; wrapMode: Text.Wrap }
            TextLabel { visible: text !== ""; text: sheetColor.text; color: Tokens.text2; width: parent.width; wrapMode: Text.Wrap; lineHeight: 1.15 }
        }
        // On a small screen the content scrolls, buttons stay visible
        Flickable {
            id: scroll
            anchors.top: head.bottom
            width: parent.width; height: Math.min(column.height, Math.max(0, parent.height - head.height - footer.height))
            contentHeight: column.height; interactive: contentHeight - height > 1; clip: interactive
            boundsBehavior: Flickable.StopAtBounds
            Column { id: column; width: scroll.width }
        }
        Offset { visible: scroll.interactive; anchors { right: parent.right; top: scroll.top; bottom: scroll.bottom } place: scroll.contentY; total: scroll.contentHeight; window: scroll.height; onTo: p => scroll.contentY = p }
        Item {
            id: footer
            anchors { top: scroll.bottom; left: parent.left; right: parent.right }
            height: Tokens.sizeControl + 2 * Tokens.space5 - Tokens.space1
            Row { id: series; anchors { right: parent.right; rightMargin: Tokens.space5; bottom: parent.bottom; bottomMargin: Tokens.space5 } spacing: Tokens.space2 }
        }
    }
}
