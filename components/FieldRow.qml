// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Item {
    id: line
    property string label
    property string description
    property string error
    property alias text: pole.text
    property alias hint: pole.hint
    property alias pole: pole
    property int fieldWidth: 280
    signal confirmed()
    width: parent ? parent.width : 0
    height: Math.max(Tokens.sizeCardRow, texts.height + 16)
    opacity: enabled ? 1 : 0.45
    Column {
        id: texts
        x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter
        width: pole.x - x - Tokens.space4; spacing: 2
        TextLabel { styleName: "emphasis"; text: line.label; width: parent.width; elide: Text.ElideRight }
        TextLabel { visible: text !== ""; styleName: "male"; width: parent.width; wrapMode: Text.WordWrap; text: line.error || line.description; color: line.error ? Tokens.error : Tokens.text2 }
    }
    Field {
        id: pole
        anchors { right: parent.right; rightMargin: Tokens.space4; verticalCenter: parent.verticalCenter }
        width: line.fieldWidth; error: line.error !== ""
        input.Accessible.name: line.label
        onConfirmed: line.confirmed()
    }
}
