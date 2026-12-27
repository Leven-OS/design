// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Rectangle {
    id: pole
    property alias text: input.text
    property string hint
    height: 96
    radius: Tokens.radiusM
    color: input.activeFocus ? Tokens.activeField : Tokens.lowered
    Behavior on color { ColorAnimation { duration: Tokens.durationInstant } }
    border { width: Tokens.frame; color: Tokens.margin }
    Flickable {
        id: scrollTarget
        anchors { fill: parent; margins: Tokens.space2 }
        contentHeight: input.height; clip: true; boundsBehavior: Flickable.StopAtBounds
        TextEdit {
            id: input
            width: scrollTarget.width; height: Math.max(implicitHeight, scrollTarget.height)
            color: Tokens.text; selectionColor: Tokens.fill; selectedTextColor: Tokens.fillText
            font.family: Tokens.fontFamily; font.pixelSize: Tokens.fontText; font.weight: Tokens.weightText
            wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText
            selectByMouse: true; activeFocusOnTab: true
            Accessible.role: Accessible.EditableText
            Accessible.name: pole.hint
            Keys.onTabPressed: nextItemInFocusChain().forceActiveFocus()
            Keys.onBacktabPressed: nextItemInFocusChain(false).forceActiveFocus()
            onCursorRectangleChanged: {
                const k = cursorRectangle
                if (k.y < scrollTarget.contentY) scrollTarget.contentY = k.y
                else if (k.y + k.height > scrollTarget.contentY + scrollTarget.height) scrollTarget.contentY = k.y + k.height - scrollTarget.height
            }
            TextLabel { visible: !input.text; text: pole.hint; color: Tokens.text2 }
        }
    }
    Offset { anchors { right: parent.right; top: parent.top; bottom: parent.bottom } place: scrollTarget.contentY; total: scrollTarget.contentHeight; window: scrollTarget.height; onTo: p => scrollTarget.contentY = p }
}
