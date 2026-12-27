// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Quick toggle: green when on, state in words under the name
PushButton {
    id: tile
    property string character
    property string label
    property string status
    property bool is_on: false
    height: 76
    main: is_on; backdrop: Tokens.card
    hintLabel: label + ", " + status
    opacity: enabled ? 1 : 0.45
    Accessible.checkable: true
    Accessible.checked: is_on
    readonly property color tint: is_on ? Tokens.fillText : Tokens.text
    Character { x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; name: tile.character; extent: 24; tint: tile.tint }
    Column {
        x: 54; width: parent.width - x - Tokens.space3; anchors.verticalCenter: parent.verticalCenter; spacing: 2
        TextLabel { width: parent.width; styleName: "emphasis"; font.family: Tokens.strongFont; text: tile.label; color: tile.tint; elide: Text.ElideRight }
        TextLabel { width: parent.width; styleName: "male"; text: tile.status; color: tile.is_on ? Tokens.fillText : Tokens.text2; elide: Text.ElideRight }
    }
}
