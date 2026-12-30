// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Question or small form over a window, which does not react meanwhile
FocusScope {
    id: card
    property string headline
    property string text
    property int breadth: 460
    property string confirmButton
    property string cancelButton: qsTr("Cancel")
    property bool canConfirm: true
    property bool dangerous: false
    property bool closeItself: true
    default property alias contents: sheetColor.contents
    signal confirmed()
    signal opened()
    signal closed()
    readonly property var window: Window.window
    property var holding: null
    property var before: null
    parent: Window.window ? Window.window.contentItem : null
    anchors.fill: parent
    z: 500
    visible: false
    function open_up() {
        if (visible) return
        before = window ? window.activeFocusItem : null
        // A picker opened from the form must be above it
        z = 500
        for (const p of parent.children) if (p !== card && p.visible && p.z >= z && p.z < 600) z = p.z + 1
        visible = true
        if (window && window.openedCards !== undefined) { holding = window; ++window.openedCards }
        forceActiveFocus()
        opened()
    }
    function closeUp() {
        if (!visible) return
        visible = false
        release()
        if (before) before.forceActiveFocus()
        before = null
        closed()
    }
    function confirm() {
        // Enter in a field reaches both the field and the form, a closed form ignores the second
        if (!canConfirm || !visible) return
        if (closeItself) closeUp()
        confirmed()
    }
    function release() { if (holding) --holding.openedCards; holding = null }
    Component.onDestruction: release()
    Keys.onEscapePressed: closeUp()
    Keys.onReturnPressed: confirm()
    Keys.onEnterPressed: confirm()
    QuestionSheet {
        id: sheetColor
        anchors.fill: parent
        breadth: card.breadth; headline: card.headline; text: card.text
        buttonList: [
            TextButton { visible: card.cancelButton !== ""; text: card.cancelButton; onTapped: card.closeUp() },
            TextButton { visible: card.confirmButton !== ""; text: card.confirmButton; main: !card.dangerous; dangerous: card.dangerous; enabled: card.canConfirm; onTapped: card.confirm() }
        ]
    }
}
