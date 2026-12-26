// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Menu above a corner button; items: text, character, description, is_on (toggle), action
Rectangle {
    id: options
    property var entries: []
    signal chosenCount()
    width: 304; height: list.height + 2 * Tokens.space1; radius: Tokens.radiusL
    color: Tokens.lockscreen
    MouseArea { anchors.fill: parent }
    Column {
        id: list
        x: Tokens.space1; y: Tokens.space1; width: parent.width - 2 * x
        Repeater {
            model: options.entries
            PushButton {
                id: entry
                required property var modelData
                width: list.width; height: modelData.description ? 56 : 44; hintLabel: modelData.text
                onTapped: { modelData.action(); if (modelData.is_on === undefined) options.chosenCount() }
                Character { x: Tokens.space3; anchors.verticalCenter: parent.verticalCenter; name: entry.modelData.character }
                Column {
                    anchors { left: parent.left; right: prep.visible ? prep.left : parent.right; leftMargin: 44; rightMargin: Tokens.space3; verticalCenter: parent.verticalCenter }
                    TextLabel { width: parent.width; elide: Text.ElideRight; styleName: "emphasis"; text: entry.modelData.text }
                    TextLabel { visible: !!entry.modelData.description; width: parent.width; elide: Text.ElideRight; styleName: "male"; color: Tokens.text2; text: entry.modelData.description || "" }
                }
                Character { id: prep; visible: entry.modelData.is_on === true; anchors { right: parent.right; rightMargin: Tokens.space3; verticalCenter: parent.verticalCenter } name: "checkmark" }
            }
        }
    }
}
