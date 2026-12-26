// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Card row: glyph and name with description left, value or arrow right
Item {
    id: line
    property string character
    // Faded glyph under the first, showing the missing part (Wi-Fi strength)
    property string underGlyph
    property var icon
    property string label
    property string description
    property string value
    property color descriptionColor: Tokens.text2
    property bool prominent: true
    property bool clickable: further
    property bool further: false
    property bool pickedOnes: false
    default property alias toRight: permission.data
    signal tapped()
    width: parent ? parent.width : 0
    height: Math.max(Tokens.sizeCardRow, texts.height + 20)
    PushButton {
        visible: line.clickable
        anchors.fill: parent
        chosen: line.pickedOnes
        hintLabel: line.label + (line.value ? ", " + line.value : "")
        onTapped: line.tapped()
    }
    Character { visible: line.underGlyph !== ""; x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; name: line.underGlyph; opacity: 0.3 }
    Character { visible: line.character !== ""; x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; name: line.character }
    Loader { active: !!line.icon; x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; sourceComponent: Icon { sourceRef: line.icon; extent: Tokens.iconRow } }
    Column {
        id: texts
        x: line.icon || line.character ? 54 : Tokens.space4
        anchors.verticalCenter: parent.verticalCenter
        width: permission.x - x - Tokens.space3; spacing: 2
        TextLabel { styleName: line.prominent ? "emphasis" : "text"; text: line.label; width: parent.width; elide: Text.ElideRight }
        TextLabel { visible: text !== ""; styleName: "male"; color: line.descriptionColor; text: line.description; width: parent.width; wrapMode: Text.WordWrap }
    }
    Row {
        id: permission
        anchors { right: end.left; rightMargin: end.width > 0 ? Tokens.space3 : 0; verticalCenter: parent.verticalCenter }
        spacing: Tokens.space2
    }
    Row {
        id: end
        anchors { right: parent.right; rightMargin: Tokens.space4; verticalCenter: parent.verticalCenter }
        spacing: Tokens.space3
        TextLabel { visible: text !== ""; anchors.verticalCenter: parent.verticalCenter; styleName: "male"; text: line.value; width: Math.min(implicitWidth, line.width * 0.4); elide: Text.ElideRight }
        Character { visible: line.further; anchors.verticalCenter: parent.verticalCenter; name: "toRight"; extent: 16; stroke: 2; tint: Tokens.text2 }
    }
}
