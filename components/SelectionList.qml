// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import "searching.js" as Searching

Form {
    id: selection
    // id, label, optional description and icon
    property var entries: []
    property string chosenItem
    readonly property bool longText: entries.length > 8
    readonly property var found: searching.text ? entries.filter(p => Searching.matches(p.label + " " + (p.description || ""), searching.text)) : entries
    signal chosenCount(string id)
    breadth: 480
    onOpened: {
        searching.text = ""
        if (longText) searching.takeFocus(); else list.forceActiveFocus()
        const i = entries.findIndex(p => p.id === chosenItem)
        list.currentIndex = i
        if (i >= 0) list.positionViewAtIndex(i, ListView.Center)
    }
    function take(id) { closeUp(); if (id !== chosenItem) chosenCount(id) }
    Keys.onPressed: u => {
        if (u.key === Qt.Key_Down) { list.incrementCurrentIndex(); u.accepted = true }
        else if (u.key === Qt.Key_Up) { list.decrementCurrentIndex(); u.accepted = true }
    }
    onConfirmed: { }
    closeItself: false
    Keys.onReturnPressed: if (found[list.currentIndex]) take(found[list.currentIndex].id)
    Field {
        id: searching
        visible: selection.longText
        x: Tokens.space5; width: parent.width - 2 * x
        character: "searchField"; hint: qsTr("Search")
        onTextChanged: list.currentIndex = 0
        onCancelled: selection.closeUp()
        onConfirmed: if (selection.found[list.currentIndex]) selection.take(selection.found[list.currentIndex].id)
    }
    Item { visible: selection.longText; width: 1; height: Tokens.space2 }
    ListView {
        id: list
        x: Tokens.space3; width: parent.width - 2 * x
        height: selection.longText ? Math.min(360, selection.height - 240) : Math.min(contentHeight, selection.height - 200)
        clip: true; boundsBehavior: Flickable.StopAtBounds
        model: selection.found
        currentIndex: -1
        delegate: PushButton {
            id: line
            required property var modelData
            required property int index
            width: ListView.view.width; height: Tokens.sizeMenuRow
            activeFocusOnTab: false
            chosen: ListView.isCurrentItem
            hintLabel: modelData.label
            Accessible.role: Accessible.ListItem
            onTapped: selection.take(modelData.id)
            Loader { active: !!line.modelData.icon; x: 10; anchors.verticalCenter: parent.verticalCenter; sourceComponent: Icon { sourceRef: line.modelData.icon; extent: Tokens.iconRow } }
            TextLabel { id: name; x: line.modelData.icon ? 46 : 10; anchors.verticalCenter: parent.verticalCenter; text: line.modelData.label; width: Math.min(implicitWidth, parent.width - x - 36); elide: Text.ElideRight; styleName: line.modelData.id === selection.chosenItem ? "emphasis" : "text" }
            TextLabel { anchors { left: name.right; leftMargin: Tokens.space3; right: marker.left; rightMargin: 4; verticalCenter: parent.verticalCenter } styleName: "male"; text: line.modelData.description || ""; elide: Text.ElideRight; horizontalAlignment: Text.AlignRight }
            Item { id: marker; anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } width: line.modelData.id === selection.chosenItem ? 20 : 4; height: 16; Character { visible: line.modelData.id === selection.chosenItem; anchors.right: parent.right; name: "checkmark"; extent: 16; stroke: 2.6; tint: Tokens.text } }
        }
        Offset { parent: list; anchors { right: parent.right; top: parent.top; bottom: parent.bottom } place: list.contentY; total: list.contentHeight; window: list.height; onTo: p => list.contentY = p }
    }
    TextLabel { visible: selection.found.length === 0; x: Tokens.space5; height: 40; verticalAlignment: Text.AlignVCenter; text: qsTr("Nothing matches.") }
}
