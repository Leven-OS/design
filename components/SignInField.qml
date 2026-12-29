// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Shapes
import Design

// Password field with a button; hints, errors, verification and success shown inside
Item {
    id: p
    property alias text: pole.text
    property string hint
    property string message
    property bool error: false
    property bool verifying: false
    property bool success: false
    property bool secret: true
    property bool caps: false
    property bool canReveal: false
    property bool revealed: false
    property string hintLabel: qsTr("Sign in")
    property int textFont: Tokens.fontText
    readonly property bool isFilled: text !== ""
    signal confirmed(string text)
    signal generic()
    signal cancelled()
    // Shown in the empty field, e.g. going back to the password
    property string otherWay
    signal otherWayChosen()
    signal writer()
    function takeFocus() { pole.takeFocus() }
    // Shake and clear; with reduced motion only the message shows
    function reject() { pole.text = ""; if (!Tokens.reduceMotion) shake.restart(); pole.takeFocus() }
    height: Tokens.sizeTargetTouch

    transform: Translate { id: offset }
    SequentialAnimation {
        id: shake
        NumberAnimation { target: offset; property: "x"; to: -8; duration: 65; easing.type: Easing.OutQuad }
        NumberAnimation { target: offset; property: "x"; to: 7; duration: 80; easing.type: Easing.InOutQuad }
        NumberAnimation { target: offset; property: "x"; to: -5; duration: 80; easing.type: Easing.InOutQuad }
        NumberAnimation { target: offset; property: "x"; to: 3; duration: 80; easing.type: Easing.InOutQuad }
        NumberAnimation { target: offset; property: "x"; to: 0; duration: 80; easing.type: Easing.OutQuad }
    }
    Field {
        id: pole
        anchors.fill: parent
        error: p.error && !p.isFilled
        readerLabel: p.message || p.hint
        input.readOnly: p.verifying || p.success
        input.echoMode: p.secret && !p.revealed ? TextInput.Password : TextInput.Normal
        input.inputMethodHints: p.secret ? Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase : Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
        input.font.pixelSize: p.textFont
        input.anchors.leftMargin: Tokens.space4
        input.anchors.rightMargin: button.width + Tokens.space3 + (isLarge.visible ? isLarge.width + Tokens.space2 : 0) + (eye.visible ? eye.width : 0) + (other.visible ? other.width : 0)
        input.opacity: p.verifying ? 0.6 : p.success ? 0 : 1
        Behavior on input.opacity { NumberAnimation { duration: Tokens.durationMedium } }
        onTextChanged: if (text) p.writer()
        onConfirmed: t => { if (!t) p.generic(); else if (!p.verifying) p.confirmed(t) }
        onCancelled: p.cancelled()
    }
    Item {
        id: messageText
        anchors { left: parent.left; right: other.visible ? other.left : button.left; leftMargin: Tokens.space4 + 5; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter }
        height: textLabel.height
        opacity: p.isFilled || p.success ? 0 : 1
        readonly property string goal: p.message || p.hint
        property bool first: true
        onGoalChanged: if (first || Tokens.reduceMotion) { textLabel.text = goal; first = false } else swap.restart()
        Component.onCompleted: { textLabel.text = goal; first = false }
        SequentialAnimation {
            id: swap
            NumberAnimation { target: textLabel; property: "opacity"; to: 0; duration: Tokens.durationInstant }
            ScriptAction { script: { textLabel.text = messageText.goal; textLabel.y = 6 } }
            ParallelAnimation {
                NumberAnimation { target: textLabel; property: "opacity"; to: 1; duration: Tokens.durationMedium }
                NumberAnimation { target: textLabel; property: "y"; to: 0; duration: Tokens.durationMedium; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve }
            }
        }
        TextLabel { id: textLabel; width: parent.width; elide: Text.ElideRight; font.pixelSize: p.textFont; color: p.error ? Tokens.error : Tokens.text2 }
    }
    TextLabel { id: isLarge; visible: p.caps && p.secret && !p.success; anchors { right: eye.visible ? eye.left : button.left; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter } styleName: "male"; color: Tokens.warning; text: qsTr("Caps Lock") }
    IconButton { id: eye; visible: p.canReveal && p.secret && p.isFilled && !p.success; tooltip: false; width: 40; height: Math.min(40, p.height); anchors { right: button.left; rightMargin: Tokens.space1; verticalCenter: parent.verticalCenter } character: p.revealed ? "noEye" : "eye"; hintLabel: p.revealed ? qsTr("Hide password") : qsTr("Show password"); onTapped: { p.revealed = !p.revealed; pole.takeFocus() } }
    TextButton {
        id: other
        visible: p.otherWay !== "" && !p.isFilled && !p.verifying && !p.success
        anchors { right: button.left; rightMargin: Tokens.space1; verticalCenter: parent.verticalCenter }
        height: Math.min(Tokens.sizeControl, p.height); backdrop: "transparent"; text: p.otherWay
        onTapped: { p.otherWayChosen(); pole.takeFocus() }
    }
    PushButton {
        id: button
        anchors { right: parent.right; rightMargin: Tokens.space1; verticalCenter: parent.verticalCenter }
        height: parent.height - 2 * Tokens.space1; width: height
        main: true; hintLabel: p.hintLabel; enabled: !p.success
        onTapped: if (p.isFilled && !p.verifying) p.confirmed(p.text)
        readonly property int character: Math.round(height * 0.54)
        Character { anchors.centerIn: parent; name: "further"; extent: button.character; tint: Tokens.fillText; opacity: p.verifying || p.success ? 0 : 1; x: p.verifying ? 8 : 0; Behavior on opacity { NumberAnimation { duration: Tokens.durationSmall } } }
        // The arc is delayed so quick checks do not flash it
        Shape {
            id: arc
            anchors.centerIn: parent; width: button.character; height: width; preferredRendererType: Shape.CurveRenderer
            opacity: p.verifying ? 1 : 0
            Behavior on opacity { SequentialAnimation { PauseAnimation { duration: p.verifying ? 120 : 0 } NumberAnimation { duration: Tokens.durationSmall } } }
            ShapePath { strokeColor: Tokens.fillText; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: arc.width / 2; centerY: centerX; radiusX: centerX - 2; radiusY: radiusX; startAngle: 0; sweepAngle: 270 } }
            RotationAnimation on rotation { running: arc.opacity > 0; from: 0; to: 360; duration: Tokens.reduceMotion ? 2400 : 900; loops: Animation.Infinite }
        }
        Shape {
            id: checkmark
            anchors.centerIn: parent; width: 24; height: 24; scale: button.character / 20; preferredRendererType: Shape.CurveRenderer
            visible: p.success
            ShapePath {
                strokeColor: Tokens.fillText; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                trim.end: p.success ? 1 : 0
                Behavior on trim.end { NumberAnimation { duration: Tokens.reduceMotion ? 0 : Tokens.durationMedium; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve } }
                PathSvg { path: "M5 12.500l4.500 4.500L19 7.500" }
            }
        }
    }
}
