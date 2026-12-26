// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Segmented choice of a few short options
Rectangle {
    id: switching
    // [[value, label], …]
    property var options: []
    property string value
    signal chosenCount(string value)
    width: series.width + 6; height: Tokens.sizeControl
    radius: Tokens.radiusM; color: Tokens.lowered
    opacity: enabled ? 1 : 0.45
    Row {
        id: series
        x: 3; y: 3
        Repeater {
            model: switching.options
            delegate: PushButton {
                id: option
                required property var modelData
                width: textLabel.implicitWidth + 2 * Tokens.space3; height: switching.height - 6
                chosen: switching.value === modelData[0]; quiet: true
                hintLabel: modelData[1]
                Accessible.role: Accessible.RadioButton
                Accessible.checkable: true
                Accessible.checked: chosen
                onTapped: if (!chosen) switching.chosenCount(modelData[0])
                TextLabel { id: textLabel; anchors.centerIn: parent; text: option.modelData[1]; styleName: option.chosen ? "emphasis" : "text"; color: option.chosen ? Tokens.text : Tokens.text2 }
            }
        }
    }
}
