// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Rectangle {
    property alias text: textLabel.text
    height: Tokens.sizeBar
    color: Tokens.bar
    Accessible.role: Accessible.Heading
    Accessible.name: text
    TextLabel { id: textLabel; anchors { left: parent.left; leftMargin: Tokens.space4; verticalCenter: parent.verticalCenter } styleName: "emphasis" }
}
