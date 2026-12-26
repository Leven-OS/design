// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Rectangle {
    id: line
    property string text
    property string toRight
    default property alias contents: innerContent.data
    width: parent ? parent.width : 0; height: Tokens.sizeStatusBar
    color: Tokens.bar
    TextLabel { x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; styleName: "male"; text: line.text; width: parent.width * 0.6; elide: Text.ElideRight; font.features: ({ "tnum": 1 }) }
    TextLabel { anchors { right: parent.right; rightMargin: Tokens.space4; verticalCenter: parent.verticalCenter } styleName: "male"; text: line.toRight; font.features: ({ "tnum": 1 }) }
    Item { id: innerContent; anchors.fill: parent }
}
