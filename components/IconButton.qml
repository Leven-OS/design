// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Glyph button; the label is required for tooltip and screen reader
PushButton {
    id: element
    property string character
    quiet: true
    property int extent: 18
    property color tint: Tokens.text
    tooltip: true
    width: Tokens.sizeControl; height: Tokens.sizeControl
    opacity: enabled ? 1 : 0.4
    Character { anchors.centerIn: parent; name: element.character; extent: element.extent; tint: element.chosen ? Tokens.text : element.tint }
}
