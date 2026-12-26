// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Page status card; green = fine or connected, only the glyph is colored
Rectangle {
    id: card
    property string character
    property string headline
    property string text
    property bool isGreen: true
    default property alias buttonList: series.data
    width: parent ? parent.width : 0; height: Math.max(92, texts.height + 2 * 20)
    radius: Tokens.radiusM; color: Tokens.card
    Character { id: big; x: Tokens.space5; anchors.verticalCenter: parent.verticalCenter; name: card.character; extent: 32; tint: card.isGreen ? Tokens.accent : Tokens.text }
    Column {
        id: texts
        anchors { left: big.right; leftMargin: 20; right: series.left; rightMargin: Tokens.space3; verticalCenter: parent.verticalCenter }
        spacing: 2
        TextLabel { width: parent.width; styleName: "headline"; text: card.headline; color: Tokens.text; elide: Text.ElideRight }
        TextLabel { visible: text !== ""; width: parent.width; text: card.text; color: Tokens.text2; wrapMode: Text.WordWrap }
    }
    Row { id: series; anchors { right: parent.right; rightMargin: Tokens.space5; verticalCenter: parent.verticalCenter } spacing: Tokens.space3 }
}
