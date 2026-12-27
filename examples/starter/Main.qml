// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

// Starting point for a new app: sidebar, toolbar, list, side pane, undo, question, empty state
import QtQuick
import Design

AppWindow {
    id: window
    title: qsTr("Notes")
    sidebar: Tokens.sizeSidebarWidth
    defaults: Qt.size(1100, 700)
    minimumWidth: 720; minimumHeight: 440
    visible: true

    property string place: "all"
    property int current: -1
    property bool paneOpen: true
    property var removed: null
    readonly property bool writes: activeFocusItem instanceof TextInput || activeFocusItem instanceof TextEdit
    readonly property var note: current >= 0 && current < notes.count ? notes.get(current) : null

    // One curve and token times for everything that moves
    component Glide: NumberAnimation { duration: Tokens.reduceMotion ? 0 : Tokens.durationMedium; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve }

    ListModel {
        id: notes
        ListElement { label: "Shopping"; body: "Bread, milk, coffee"; group: "home" }
        ListElement { label: "Trip to the mountains"; body: "Book the cottage until Friday."; group: "home" }
        ListElement { label: "Meeting notes"; body: "Send the plan to everyone."; group: "work" }
    }

    function shown(group, label) { return (place === "all" || place === group) && (!search.text || label.toLowerCase().includes(search.text.toLowerCase())) }
    function count() { let n = 0; for (let i = 0; i < notes.count; ++i) if (shown(notes.get(i).group, notes.get(i).label)) ++n; return n }
    // Arrows walk the rows that are shown, in the order on screen
    function step(by) {
        for (let i = current + by; i >= 0 && i < notes.count; i += by)
            if (shown(notes.get(i).group, notes.get(i).label)) { current = i; list.positionViewAtIndex(i, ListView.Contain); return }
    }
    function add() {
        notes.insert(0, { label: qsTr("New note"), body: "", group: place === "work" ? "work" : "home" })
        current = 0; paneOpen = true; search.closeUp()
        Qt.callLater(title.takeFocus)
    }
    // Reversible actions run at once and offer Undo instead of asking
    function erase(i) {
        if (i < 0) return
        const n = notes.get(i)
        removed = { at: i, value: { label: n.label, body: n.body, group: n.group } }
        current = -1
        notes.remove(i)
        // The keyboard keeps its place in the list
        if (list.activeFocus) { current = i - 1; step(1) }
        message.notify(qsTr("Deleted: %1").arg(removed.value.label), qsTr("Undo"), () => window.undo())
    }
    function undo() {
        if (!removed) return
        notes.insert(removed.at, removed.value)
        current = removed.at
        removed = null
        message.closeUp()
    }

    Shortcut { sequences: [StandardKey.New]; onActivated: window.add() }
    Shortcut { sequences: [StandardKey.Find]; onActivated: search.open_up() }
    Shortcut { sequences: [StandardKey.Undo]; enabled: !window.writes; onActivated: window.undo() }
    Shortcut { sequences: [StandardKey.Delete]; enabled: !window.writes; onActivated: window.erase(window.current) }
    Shortcut { sequence: "Alt+P"; onActivated: window.paneOpen = !window.paneOpen }

    // Places: full-width entries, the selected one is only lighter
    Column {
        width: window.sidebar; y: Tokens.space2
        Repeater {
            model: [["all", qsTr("All notes"), "doc"], ["home", qsTr("Home"), "home"], ["work", qsTr("Work"), "folder"]]
            SidebarEntry {
                required property var modelData
                text: modelData[1]; character: modelData[2]
                chosen: window.place === modelData[0]
                onTapped: { window.place = modelData[0]; window.current = -1 }
            }
        }
    }

    Item {
        anchors { fill: parent; leftMargin: window.sidebar }

        ToolbarRow {
            id: toolbar
            z: 2
            // One primary button in the window
            TextButton { anchors.verticalCenter: parent.verticalCenter; main: true; character: "plus"; text: qsTr("New note"); onTapped: window.add() }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: Tokens.space1
                GrowingSearch { id: search; hint: qsTr("Search notes") }
                IconButton { quiet: true; chosen: window.paneOpen; character: "paneRight"; hintLabel: qsTr("Details (Alt+P)"); onTapped: window.paneOpen = !window.paneOpen }
            }
        }

        ListView {
            id: list
            anchors { left: parent.left; right: pane.left; top: toolbar.bottom; bottom: status.top }
            clip: true; boundsBehavior: Flickable.StopAtBounds
            model: notes
            // One Tab stop for the whole list
            activeFocusOnTab: true
            onActiveFocusChanged: if (activeFocus && window.current < 0) window.step(1)
            Keys.onUpPressed: window.step(-1)
            Keys.onDownPressed: window.step(1)
            Keys.onReturnPressed: window.paneOpen = true
            // Others close the gap, a returning row arrives from the left
            add: Transition { Glide { property: "x"; from: -Tokens.space7 } Glide { property: "opacity"; from: 0; to: 1 } }
            remove: Transition { Glide { property: "opacity"; to: 0 } }
            displaced: Transition { Glide { properties: "y" } }
            move: Transition { Glide { properties: "y" } }
            delegate: Item {
                id: row
                required property int index
                required property string label
                required property string body
                required property string group
                readonly property bool matches: window.shown(group, label)
                width: ListView.view.width; height: matches ? Tokens.sizeCardRow : 0; visible: matches
                PushButton {
                    id: button
                    anchors.fill: parent; corner: 0; activeFocusOnTab: false
                    chosen: window.current === row.index
                    hintLabel: row.label
                    onTapped: { window.current = row.index; list.forceActiveFocus() }
                    onRightClick: (x, y) => { window.current = row.index; menu.reveal(button, x, y, "") }
                    Character { x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; name: "doc" }
                    Column {
                        anchors { left: parent.left; leftMargin: 52; right: parent.right; rightMargin: Tokens.space4; verticalCenter: parent.verticalCenter }
                        TextLabel { width: parent.width; elide: Text.ElideRight; styleName: "emphasis"; text: row.label }
                        TextLabel { width: parent.width; elide: Text.ElideRight; styleName: "male"; text: row.body }
                    }
                }
            }
            Offset { parent: list; anchors { right: parent.right; top: parent.top; bottom: parent.bottom } place: list.contentY; total: list.contentHeight; window: list.height; onTo: p => list.contentY = p }
        }

        // An empty view says what to do next
        Column {
            visible: window.count() === 0
            anchors.centerIn: list; spacing: Tokens.space3
            TextLabel { anchors.horizontalCenter: parent.horizontalCenter; styleName: "headline"; text: search.text ? qsTr("Nothing matches") : qsTr("No notes here yet") }
            TextButton { anchors.horizontalCenter: parent.horizontalCenter; visible: !search.text; text: qsTr("Write one"); onTapped: window.add() }
        }

        StatusLine {
            id: status
            anchors.bottom: parent.bottom
            width: parent.width - pane.width
            text: qsTr("%n note(s)", "", window.count())
        }

        // Slides by width; the content keeps its width so nothing reflows on the way
        Item {
            id: pane
            anchors { top: toolbar.bottom; bottom: parent.bottom; right: parent.right }
            width: window.paneOpen ? 300 : 0
            clip: true; visible: width > 0
            property bool prepared: false
            Component.onCompleted: Qt.callLater(() => prepared = true)
            Behavior on width { enabled: pane.prepared; Glide {} }
            Rectangle {
                width: 300; height: parent.height; color: Tokens.lowered
                TextLabel { visible: !window.note; x: Tokens.space4; y: Tokens.space4; color: Tokens.text2; text: qsTr("Choose a note.") }
                Column {
                    visible: !!window.note
                    x: Tokens.space4; y: Tokens.space4; width: parent.width - 2 * x; spacing: Tokens.space3
                    Field {
                        id: title
                        width: parent.width; hint: qsTr("Title")
                        text: window.note ? window.note.label : ""
                        input.onTextEdited: notes.setProperty(window.current, "label", text)
                    }
                    InputField {
                        id: content
                        width: parent.width; height: 200; hint: qsTr("Write here")
                        readonly property string saved: window.note ? window.note.body : ""
                        onSavedChanged: if (text !== saved) text = saved
                        onTextChanged: if (window.note && text !== saved) notes.setProperty(window.current, "body", text)
                    }
                    TextButton { character: "trash"; text: qsTr("Delete"); onTapped: window.erase(window.current) }
                }
            }
        }

        Message { id: message; anchors { horizontalCenter: list.horizontalCenter; bottom: status.top; bottomMargin: Tokens.space4 } }
    }

    PopupMenu {
        id: menu
        z: 50
        entries: [
            { text: qsTr("Open"), action: () => window.paneOpen = true },
            { text: qsTr("Delete"), hotkey: "Del", action: () => window.erase(window.current) },
            { text: qsTr("Delete all notes…"), separated: true, action: () => question.reveal() }
        ]
    }
    // Ask only before what cannot be undone
    Dialog {
        id: question
        headline: qsTr("Delete all notes?")
        text: qsTr("This can't be undone.")
        buttonList: [{ text: qsTr("Cancel"), action: () => {} }, { text: qsTr("Delete all"), destructive: true, action: () => { window.current = -1; window.removed = null; notes.clear() } }]
    }
}
