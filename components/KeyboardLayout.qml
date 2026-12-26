// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import org.kde.plasma.workspace.keyboardlayout as K

PushButton {
    id: button
    // Language code only, the screen reader gets the full name
    property bool shorten: false
    readonly property var language: status.layoutsList && status.layoutsList.length > 1 ? status.layoutsList[status.layout] : null
    // Also hides the space around the button
    readonly property bool needed: language !== null
    visible: needed
    width: textLabel.width + 2 * Tokens.space2; height: 36
    hintLabel: qsTr("Keyboard: %1").arg(language ? language.longName : "")
    onTapped: status.switchToNextLayout()
    K.KeyboardLayout { id: status }
    TextLabel { id: textLabel; anchors.centerIn: parent; styleName: button.shorten ? "emphasis" : "text"; text: button.shorten && button.language ? String(button.language.displayName || button.language.shortName).toUpperCase() : button.hintLabel }
}
