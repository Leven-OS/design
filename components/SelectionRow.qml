// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

CardRow {
    id: line
    property string picked
    property string valueTitle: { const p = entries.find(p => p.id === picked); return p ? p.label : picked }
    property var valueIcon
    property alias entries: list.entries
    property string listHeading: label
    signal chosenCount(string id)
    function open_up() { list.open_up() }
    opacity: enabled ? 1 : 0.45
    PushButton {
        width: Math.min(300, arrow.width + textLabel.implicitWidth + textLabel.x + Tokens.space4); height: Tokens.sizeControl
        anchors.verticalCenter: parent.verticalCenter
        backdrop: Tokens.button
        hintLabel: line.label + ": " + line.valueTitle
        onTapped: list.open_up()
        Loader { active: !!line.valueIcon; x: 8; anchors.verticalCenter: parent.verticalCenter; sourceComponent: Icon { sourceRef: line.valueIcon; extent: 20 } }
        TextLabel { id: textLabel; x: line.valueIcon ? 36 : Tokens.space3; width: parent.width - x - arrow.width - Tokens.space3; anchors.verticalCenter: parent.verticalCenter; text: line.valueTitle; elide: Text.ElideRight }
        Character { id: arrow; anchors { right: parent.right; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter } name: "down"; extent: 16; tint: Tokens.text2 }
    }
    SelectionList { id: list; headline: line.listHeading; chosenItem: line.picked; onChosenCount: id => line.chosenCount(id) }
}
