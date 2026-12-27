// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Item {
    id: line
    property string label
    property string value
    width: parent ? parent.width : 0; height: Math.max(40, valueText.height + 16)
    TextLabel { id: name; x: Tokens.space4; y: (40 - height) / 2; width: 248; text: line.label; color: Tokens.text2; elide: Text.ElideRight }
    TextEdit {
        id: valueText
        anchors { left: name.right; leftMargin: Tokens.space3; right: parent.right; rightMargin: Tokens.space4 }
        y: name.y
        text: line.value; readOnly: true; selectByMouse: true; textFormat: TextEdit.PlainText; wrapMode: TextEdit.Wrap; activeFocusOnTab: false
        color: Tokens.text; selectionColor: Tokens.fill; selectedTextColor: Tokens.fillText
        font.pixelSize: Tokens.fontText; font.weight: Tokens.weightText
        Accessible.role: Accessible.StaticText
        Accessible.name: line.label + ": " + line.value
    }
}
