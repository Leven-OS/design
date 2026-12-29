// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Context menu; item: text, action, optional hotkey (label only), separated, isChecked, is_off, icon
Item {
    id: menu
    property var entries: []
    property string subject
    property int breadth: 228
    anchors.fill: parent
    visible: false
    property Item before: null
    // Strip at the bottom the menu must not cover
    property int bottomInset: 0
    readonly property bool windowActive: Window.active
    onWindowActiveChanged: if (!windowActive && visible) closeUp()
    property point place
    function reveal(element, x, y, id) {
        subject = id
        const p = element.mapToItem(menu, x, y)
        place = Qt.point(p.x, p.y)
        if (!visible) before = menu.Window.activeFocusItem
        visible = true
        appear.restart()
        forceActiveFocus()
    }
    function closeUp() {
        const p = before
        before = null
        visible = false
        if (p && p.visible) p.forceActiveFocus()
    }
    // Next item; the window focus chain is circular, skip what is outside the menu
    function offset(ahead) {
        const inMenu = p => { for (; p; p = p.parent) if (p === menu) return true; return false }
        let p = menu.Window.activeFocusItem || menu
        for (let i = 0; i < 400; ++i) {
            p = p.nextItemInFocusChain(ahead)
            if (!p) return
            if (p !== menu && p.enabled && inMenu(p)) { p.forceActiveFocus(Qt.TabFocusReason); return }
        }
    }
    Keys.onPressed: e => {
        if (e.key === Qt.Key_Escape) closeUp()
        else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) offset(true)
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) offset(false)
        e.accepted = true
    }
    // A right press goes on to what is below, so another menu opens there at once
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: u => { menu.closeUp(); if (u.button === Qt.RightButton) u.accepted = false } onWheel: menu.closeUp() }
    Rectangle {
        id: card
        // Follows the height, entries are laid out a moment later
        x: Math.max(8, Math.min(menu.place.x, menu.width - width - 8)); y: Math.max(8, Math.min(menu.place.y, menu.height - menu.bottomInset - height - 8))
        width: menu.breadth; height: column.height + 12
        radius: Tokens.radiusM
        color: Tokens.raised; border { width: 1; color: Tokens.margin }
        transform: Translate { id: slide }
        Appear { id: appear; item: card; shift: slide }
        Column {
            id: column
            x: 6; y: 6; width: parent.width - 12
            Repeater {
                model: menu.entries
                delegate: Column {
                    id: entry
                    required property var modelData
                    Item { visible: entry.modelData.separated === true; width: column.width; height: 9; Rectangle { y: 4; width: parent.width; height: 1; color: Tokens.line } }
                    PushButton {
                    width: column.width; height: Tokens.sizeControl; corner: Tokens.radiusS
                    enabled: !entry.modelData.is_off; opacity: enabled ? 1 : 0.45
                    hintLabel: entry.modelData.text
                    onTapped: { menu.closeUp(); entry.modelData.action() }
                    Character { visible: !!entry.modelData.icon; x: 10; anchors.verticalCenter: parent.verticalCenter; name: entry.modelData.icon || ""; extent: 18; tint: entry.modelData.isChecked === true ? Tokens.accent : Tokens.text2 }
                    TextLabel { x: entry.modelData.icon ? 38 : 12; anchors.verticalCenter: parent.verticalCenter; text: entry.modelData.text }
                    TextLabel { anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } styleName: "male"; text: entry.modelData.hotkey || "" }
                    Character { visible: entry.modelData.isChecked === true; anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } name: "checkmark"; extent: 16; tint: Tokens.accent }
                    }
                }
            }
        }
    }
}
