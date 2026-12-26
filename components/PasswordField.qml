// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Field {
    id: pole
    property bool revealed: false
    input.echoMode: revealed ? TextInput.Normal : TextInput.Password
    input.anchors.rightMargin: eye.width + 4
    input.inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
    IconButton {
        id: eye
        anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
        width: 28; height: 28; corner: Tokens.radiusXs
        character: "eye"; chosen: pole.revealed
        hintLabel: pole.revealed ? qsTr("Hide password") : qsTr("Show password")
        onTapped: pole.revealed = !pole.revealed
    }
}
