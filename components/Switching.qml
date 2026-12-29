// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Segmented choice of a few short options; the highlight slides to the chosen one
Rectangle {
    id: switching
    // [[value, label, glyph instead of text], …]
    property var options: []
    property string value
    signal chosenCount(string value)
    width: series.width + 6; height: Tokens.sizeControl
    radius: Tokens.radiusM; color: Tokens.lowered
    opacity: enabled ? 1 : 0.45
    readonly property Item current: { repeater.count; const i = options.findIndex(o => o[0] === value); return i < 0 ? null : repeater.itemAt(i) }
    property bool prepared: false
    Component.onCompleted: Qt.callLater(() => prepared = true)
    Rectangle {
        visible: !!switching.current
        x: 3 + (switching.current ? switching.current.x : 0); y: 3
        width: switching.current ? switching.current.width : 0; height: switching.height - 6
        radius: Tokens.radiusM; color: Tokens.is_active; border { width: Tokens.frame; color: Tokens.margin }
        component Glide: NumberAnimation { duration: Tokens.reduceMotion ? 0 : Tokens.durationMedium; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve }
        Behavior on x { enabled: switching.prepared; Glide {} }
        Behavior on width { enabled: switching.prepared; Glide {} }
    }
    Row {
        id: series
        x: 3; y: 3
        Repeater {
            id: repeater
            model: switching.options
            delegate: PushButton {
                id: option
                required property var modelData
                readonly property bool isChecked: switching.value === modelData[0]
                width: modelData[2] ? Tokens.sizeControl : textLabel.implicitWidth + 2 * Tokens.space3; height: switching.height - 6
                hintLabel: modelData[1]; tooltip: !!modelData[2]
                Accessible.role: Accessible.RadioButton
                Accessible.checkable: true
                Accessible.checked: isChecked
                onTapped: if (!isChecked) switching.chosenCount(modelData[0])
                TextLabel { id: textLabel; visible: !option.modelData[2]; anchors.centerIn: parent; text: option.modelData[1]; styleName: "emphasis"; color: option.isChecked ? Tokens.text : Tokens.text2 }
                Loader { active: !!option.modelData[2]; anchors.centerIn: parent; sourceComponent: Character { name: option.modelData[2]; extent: 18; tint: option.isChecked ? Tokens.text : Tokens.text2 } }
            }
        }
    }
}
