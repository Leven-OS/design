// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Scrolling page of cards with subpages, row search and scroll to focus
Flickable {
    id: page
    property string headline
    default property alias contents: column.data
    property alias beside: besideHeading.data
    readonly property int margin: width < 640 ? Tokens.space5 : 44
    // Cards do not stretch on wide windows
    readonly property int contentBreadth: Math.min(width - 2 * margin, Tokens.sizeContentWidth)
    // Open subpage and its titles: { vpn: "VPN" }; empty = main
    property string cast
    property var parts: ({})
    // Row name -> subpage it is on
    property var whereToSearch: ({})
    // Subpage the back arrow leads to, if not main
    property string parentPart: ""
    property bool hasBack: cast !== ""
    signal back()
    onCastChanged: contentY = 0
    contentHeight: everything.height
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    function reveal(element) {
        for (let p = element; p; p = p.parent) if (p === everything) {
            const y = element.mapToItem(everything, 0, 0).y
            if (y < contentY + 48) contentY = Math.max(0, y - 48)
            else if (y + element.height > contentY + height - 16) contentY = Math.max(0, Math.min(contentHeight - height, y + element.height - height + 16))
            return
        }
    }
    // Finds a row or heading by name, scrolls and highlights; content may arrive late
    function find(label, attempts = 12) {
        cast = whereToSearch[label] ?? ""
        const walk = p => {
            if (!p.visible) return null
            if (p.label === label || p.text === label && p.height >= 20) return p
            for (const d of p.children) { const n = walk(d); if (n) return n }
            return null
        }
        const element = walk(column)
        if (element) {
            reveal(element)
            const m = element.mapToItem(everything, 0, 0)
            highlight.x = m.x; highlight.y = m.y; highlight.width = element.width; highlight.height = element.height
            flash.restart()
        } else if (attempts > 0) {
            again.label = label; again.attempts = attempts - 1; again.restart()
        }
    }
    Timer { id: again; property string label; property int attempts; interval: 120; onTriggered: page.find(label, attempts) }
    Rectangle {
        id: highlight
        radius: Tokens.radiusM; z: 1
        color: "transparent"; opacity: 0
        border { width: Tokens.focusWidth; color: Tokens.accent }
        SequentialAnimation on opacity {
            id: flash
            running: false
            NumberAnimation { to: 1; duration: Tokens.durationSmall }
            PauseAnimation { duration: 1400 }
            NumberAnimation { to: 0; duration: Tokens.durationMedium }
        }
    }
    Column {
        id: everything
        x: (page.width - width) / 2; width: page.contentBreadth
        bottomPadding: Tokens.space6
        Item {
            width: parent.width; height: 68
            IconButton { id: arrow; visible: page.hasBack; x: -Tokens.space2; y: 4; character: "toLeft"; extent: 20; hintLabel: qsTr("Back"); onTapped: { page.back(); page.cast = page.parentPart } }
            TextLabel {
                anchors { left: parent.left; leftMargin: page.hasBack ? 38 : 0; right: besideHeading.left; rightMargin: Tokens.space4; verticalCenter: arrow.verticalCenter }
                styleName: "big"; text: page.cast ? page.parts[page.cast] ?? "" : page.headline; elide: Text.ElideRight
                Accessible.role: Accessible.Heading; Accessible.name: text
            }
            Row { id: besideHeading; visible: page.cast === ""; anchors { right: parent.right; verticalCenter: arrow.verticalCenter } spacing: Tokens.space2 }
        }
        Column { id: column; width: parent.width }
    }
    Offset { parent: page; anchors { right: parent.right; top: parent.top; bottom: parent.bottom } place: page.contentY; total: page.contentHeight; window: page.height; onTo: p => page.contentY = p }
}
