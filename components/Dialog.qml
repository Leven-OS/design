// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Question over a window; button: text, action, main, destructive; Esc closes
Item {
    id: dialog
    property string headline
    property string text
    property var buttonList: []
    property int focusedIndex: 0
    default property alias innerContent: custom.data
    signal closed()
    signal cancelled()
    anchors.fill: parent
    visible: false
    z: 60
    function reveal() { visible = true }
    onVisibleChanged: if (visible) Qt.callLater(() => { const t = series.itemAt(focusedIndex); if (t) t.forceActiveFocus() })
    function closeUp() { visible = false; closed() }
    Shortcut { sequence: "Escape"; enabled: dialog.visible; onActivated: { dialog.closeUp(); dialog.cancelled() } }
    QuestionSheet {
        anchors.fill: parent
        headline: dialog.headline; text: dialog.text
        Column { id: custom; x: Tokens.space5; width: parent.width - 2 * x; spacing: Tokens.space2 }
        buttonList: Repeater {
            id: series
            model: dialog.buttonList
            delegate: TextButton {
                required property var modelData
                required property int index
                function further(o) { series.itemAt((index + o + series.count) % series.count).forceActiveFocus(Qt.TabFocusReason) }
                Keys.onTabPressed: further(1)
                Keys.onBacktabPressed: further(-1)
                Keys.onRightPressed: further(1)
                Keys.onLeftPressed: further(-1)
                main: modelData.main === true; dangerous: modelData.destructive === true
                text: modelData.text
                onTapped: { const a = modelData.action; dialog.closeUp(); a() }
            }
        }
    }
}
