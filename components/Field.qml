// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Single-line text field with hint placeholder and optional left glyph
Rectangle {
    id: pole
    property alias text: input.text
    property alias input: input
    property string hint
    // Screen reader text when someone else draws the placeholder
    property string readerLabel: hint
    property string character
    property bool error: false
    signal confirmed(string text)
    signal cancelled()
    function takeFocus() { input.forceActiveFocus() }
    height: Tokens.sizeControl
    radius: Tokens.radiusM
    // Lights up while typing; a border only for errors, visible without background color
    color: input.activeFocus ? Tokens.activeField : Tokens.lowered
    Behavior on color { ColorAnimation { duration: Tokens.durationInstant } }
    border { width: error ? Tokens.focusWidth : Tokens.frame; color: error ? Tokens.error : Tokens.margin }
    Character { id: marker; visible: pole.character !== ""; x: Tokens.space3; anchors.verticalCenter: parent.verticalCenter; name: pole.character || "searchField"; extent: 16; tint: Tokens.text2 }
    TextInput {
        id: input
        anchors { left: pole.character ? marker.right : parent.left; right: parent.right; leftMargin: Tokens.space2; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter }
        color: Tokens.text; selectionColor: Tokens.fill; selectedTextColor: Tokens.fillText
        font.family: Tokens.fontFamily; font.pixelSize: Tokens.fontText; font.weight: Tokens.weightText
        // The default password dots are almost letter-sized
        passwordCharacter: "•"
        font.letterSpacing: echoMode === TextInput.Password && text ? 3 : 0
        clip: true; selectByMouse: true; activeFocusOnTab: true
        Accessible.role: Accessible.EditableText
        Accessible.name: pole.readerLabel
        onAccepted: pole.confirmed(text)
        Keys.onEscapePressed: pole.cancelled()
        TextLabel { visible: !input.text; text: pole.hint; color: Tokens.text2; anchors.verticalCenter: parent.verticalCenter }
    }
}
