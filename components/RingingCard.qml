// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Ringing alarm or timer card, also on the lock screen
Rectangle {
    id: card
    // Alarm times, empty string for the timer
    property var ringing: []
    signal turnOff()
    signal postpone()
    property var latest: []
    onRingingChanged: if (ringing.length) latest = ringing
    readonly property var timestamps: latest.filter(z => z !== "")
    width: 400; height: contents.height + 2 * Tokens.space5
    radius: Tokens.radiusL; color: Tokens.raised; border { width: 1; color: Tokens.margin }
    Accessible.role: Accessible.AlertMessage
    Accessible.name: headline.text
    MouseArea { anchors.fill: parent }
    Column {
        id: contents
        x: Tokens.space5; y: Tokens.space5; width: parent.width - 2 * x; spacing: Tokens.space4
        Row {
            spacing: Tokens.space3
            Character { anchors.verticalCenter: parent.verticalCenter; name: "clock"; extent: 24 }
            TextLabel { id: headline; styleName: "headline"; text: card.timestamps.length ? card.timestamps.join(", ") : qsTr("Time's up") }
            TextLabel { visible: card.timestamps.length > 0 && card.timestamps.length < card.latest.length; anchors.baseline: headline.baseline; styleName: "male"; text: qsTr("and the timer ended") }
        }
        Row {
            spacing: Tokens.space2
            TextButton { main: true; text: qsTr("Turn off"); onTapped: card.turnOff() }
            TextButton { text: qsTr("Snooze for 10 minutes"); onTapped: card.postpone() }
        }
    }
}
