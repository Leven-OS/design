// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Rectangle {
    default property alias contents: innerContent.data
    width: parent ? parent.width : 0; height: Tokens.sizeToolbar
    color: "transparent"
    Item { id: innerContent; anchors { fill: parent; leftMargin: Tokens.space2; rightMargin: Tokens.space2 } }
}
