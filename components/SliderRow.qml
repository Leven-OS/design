// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Item {
    id: line
    property string character
    property alias label: name.text
    property string description
    property string valueText
    property alias sliderBar: sliderBar
    signal change(int value)
    width: parent ? parent.width : 0
    height: Tokens.sizeCardRow
    Character { visible: line.character !== ""; x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; name: line.character || "info" }
    Column {
        id: texts
        x: line.character ? 54 : Tokens.space4; anchors.verticalCenter: parent.verticalCenter; width: line.description ? 296 : Math.max(128, Math.min(name.implicitWidth, 296)); spacing: 2
        TextLabel { id: name; styleName: "emphasis"; width: parent.width; elide: Text.ElideRight }
        TextLabel { visible: text !== ""; styleName: "male"; text: line.description; width: parent.width; elide: Text.ElideRight }
    }
    SliderBar {
        id: sliderBar
        anchors { left: texts.right; right: value.left; leftMargin: Tokens.space3; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter }
        hintLabel: line.label
        onChange: h => line.change(h)
    }
    TextLabel {
        id: value
        anchors { right: parent.right; rightMargin: Tokens.space4; verticalCenter: parent.verticalCenter }
        width: 76; horizontalAlignment: Text.AlignRight
        text: line.valueText; font.features: ({ "tnum": 1 })
    }
}
