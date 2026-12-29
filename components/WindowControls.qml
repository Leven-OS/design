// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import Design.Core

// Window buttons for a window with its own header, drawn like in decoration/decoration.cpp
Row {
    id: controls
    readonly property var window: Window.window
    readonly property bool is_large: !!window && window.visibility === Window.Maximized
    function maximize() { if (is_large) window.showNormal(); else window.showMaximized() }
    height: Tokens.sizeTitleBar; rightPadding: Tokens.space1
    opacity: window && window.active ? 1 : 0.7
    component Knob: PushButton {
        id: knob
        property int kind
        quiet: true; tooltip: true; activeFocusOnTab: false
        width: 32; height: parent.height
        Rectangle {
            anchors.centerIn: parent
            width: Tokens.sizeWindowButton; height: width; radius: Math.min(Tokens.radiusS, width / 2)
            color: knob.isHovered ? (knob.kind === 2 ? Tokens.closeAction : Tokens.is_active) : "transparent"
        }
        Canvas {
            id: sign
            anchors.centerIn: parent; width: 12; height: 12
            readonly property color tint: knob.kind === 2 && knob.isHovered ? Tokens.fillText : Tokens.wheelText
            readonly property bool restores: controls.is_large
            onTintChanged: requestPaint()
            onRestoresChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"); c.reset(); c.strokeStyle = tint; c.lineWidth = 1.3; c.lineCap = "round"; c.lineJoin = "round"
                const line = (...p) => { c.beginPath(); c.moveTo(p[0], p[1]); for (let i = 2; i < p.length; i += 2) c.lineTo(p[i], p[i + 1]); c.stroke() }
                if (knob.kind === 0) line(3, 6, 9, 6)
                else if (knob.kind === 2) { line(3.25, 3.25, 8.75, 8.75); line(8.75, 3.25, 3.25, 8.75) }
                else if (restores) { c.strokeRect(2.5, 4.5, 5, 5); line(4.5, 2.5, 9.5, 2.5, 9.5, 7.5) }
                else c.strokeRect(3, 3, 6, 6)
            }
        }
    }
    Knob { kind: 0; backdrop: "transparent"; hintLabel: qsTr("Minimize"); onTapped: controls.window.showMinimized() }
    Knob { kind: 1; hintLabel: controls.is_large ? qsTr("Restore") : qsTr("Maximize (right click for layouts)"); onTapped: controls.maximize(); onRightClick: Controls.tiling(controls.window) }
    Knob { kind: 2; hintLabel: qsTr("Close"); onTapped: controls.window.close() }
}
