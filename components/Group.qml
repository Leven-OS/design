// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Column {
    id: group
    property string label
    property bool first: false
    property bool vacant: false
    default property alias contents: body.data
    property alias toRight: permission.data
    width: parent ? parent.width : 0
    Item {
        visible: group.label !== ""
        width: parent.width; height: group.first ? 34 : 58
        Accessible.role: Accessible.Heading
        Accessible.name: group.label
        TextLabel { anchors { left: parent.left; right: permission.left; rightMargin: Tokens.space3; bottom: parent.bottom; bottomMargin: 10 } text: group.label; styleName: "emphasis"; font.family: Tokens.strongFont; elide: Text.ElideRight }
        Row { id: permission; anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 8 } spacing: Tokens.space2 }
    }
    Item { visible: group.label === "" && !group.first; width: 1; height: Tokens.space3 }
    Rectangle {
        width: parent.width; height: body.height
        radius: Tokens.radiusM; color: group.vacant ? "transparent" : Tokens.card
        border { width: group.vacant ? 0 : Tokens.frame; color: Tokens.margin }
        Column { id: body; width: parent.width }
    }
}
