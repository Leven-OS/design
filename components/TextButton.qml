// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

PushButton {
    id: button
    property string text: hintLabel
    property string character
    // Takes something that cannot be restored
    property bool dangerous: false
    property int least: 0
    property color tint: main || dangerous ? Tokens.fillText : Tokens.text
    width: Math.max(least, (character ? 38 : Tokens.space4) + textLabel.implicitWidth + Tokens.space4); height: Tokens.sizeControl
    backdrop: dangerous ? Tokens.closeAction : Tokens.button
    hintLabel: text
    opacity: enabled ? 1 : 0.45
    Character { visible: button.character !== ""; x: Tokens.space3; anchors.verticalCenter: parent.verticalCenter; name: button.character || "info"; extent: 18; tint: button.tint }
    TextLabel { id: textLabel; x: button.character ? 38 : (parent.width - implicitWidth) / 2; anchors.verticalCenter: parent.verticalCenter; text: button.text; styleName: "emphasis"; font.pixelSize: Tokens.fontButton; color: button.tint }
}
