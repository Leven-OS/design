// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Column {
    id: list
    property var sound: null
    Repeater {
        id: lines
        model: list.sound ? list.sound.model : null
        delegate: PushButton {
            id: line
            required property var model
            readonly property string kind: (model.FormFactor + " " + model.IconName + " " + model.Name).toLowerCase()
            // The sound server's dummy output is not a real device
            visible: model.Name !== "auto_null" && !String(model.Name).endsWith(".monitor")
            width: list.width; height: visible ? Tokens.sizeTargetTouch : 0; inset: 2
            backdrop: model.Default ? Tokens.chosenCount : "transparent"
            hintLabel: model.Description
            Accessible.role: Accessible.RadioButton
            Accessible.checkable: true
            Accessible.checked: model.Default === true
            onTapped: list.sound.selection(model.PulseObject)
            Character { x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; name: list.sound.input ? "microphone" : /head(set|phone)|slu[cč]h/.test(line.kind) ? "headphones" : /hdmi|displayport|video/.test(line.kind) ? "screen" : "speaker" }
            TextLabel { x: 48; width: parent.width - x - Tokens.space4; anchors.verticalCenter: parent.verticalCenter; text: line.model.Description; elide: Text.ElideRight; styleName: line.model.Default ? "emphasis" : "text" }
        }
    }
    TextLabel { visible: lines.count === 0 || (!!list.sound && list.sound.input && list.sound.output === null); x: Tokens.space4; height: Tokens.sizeTargetTouch; verticalAlignment: Text.AlignVCenter; text: list.sound && list.sound.input ? qsTr("No microphone was found.") : qsTr("No sound device was found.") }
}
