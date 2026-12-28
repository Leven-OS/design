// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// One of a few large answers: glyph, name and one line under it
PushButton {
    id: button
    property string character
    property string label
    property string description
    readonly property color ink: main ? Tokens.fillText : Tokens.text
    property int least: 176
    width: 264; height: Math.max(least, column.height + 2 * Tokens.space5)
    corner: Tokens.radiusL
    backdrop: Tokens.button
    hintLabel: label + ", " + description
    Column {
        id: column
        anchors.centerIn: parent; width: parent.width - 2 * Tokens.space4; spacing: Tokens.space3
        Character { anchors.horizontalCenter: parent.horizontalCenter; name: button.character || "info"; extent: 40; tint: button.ink }
        Column {
            width: parent.width; spacing: Tokens.space1
            TextLabel { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: button.label; styleName: "headline"; color: button.ink }
            TextLabel { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: button.description; styleName: "male"; color: button.ink }
        }
    }
}
