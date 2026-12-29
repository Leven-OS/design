// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Effects
import Design

// Layer above windows (menu, side panel); lighter with border, the window enables blur
Item {
    id: area
    // Opening grows from the button's edge, nothing scales so text stays sharp
    property bool expanded: true
    property bool message: false
    property real procedure: 0
    // How far the closed state sits from the open one, and whether it also fades
    property int travel: Math.min(Tokens.slideOut, (message ? width : height) * 0.4)
    property bool fades: true
    // Currently visible part in parent coordinates, used for background blur
    readonly property int hiddenNotice: Math.round((1 - procedure) * travel)
    readonly property rect shown: Qt.rect(x + (message ? hiddenNotice : 0), y + (message ? 0 : hiddenNotice), width - (message ? hiddenNotice : 0), height - (message ? 0 : hiddenNotice))
    default property alias contents: contents.data
    opacity: fades ? Math.min(1, procedure * 2) : 1
    Component.onCompleted: if (expanded) procedure = 1
    onExpandedChanged: {
        motion.stop()
        motion.to = expanded ? 1 : 0
        motion.duration = expanded ? Tokens.durationLarge : Tokens.durationSmall
        motion.easing.bezierCurve = expanded ? Tokens.moveCurve : Tokens.exitCurve
        motion.start()
    }
    NumberAnimation { id: motion; target: area; property: "procedure"; easing.type: Easing.BezierSpline }
    // Shadow only outside, inside is cut out or it darkens the translucent surface
    Item {
        id: shadows
        x: -Tokens.shadowOverhang + (area.message ? area.hiddenNotice : 0); y: -Tokens.shadowOverhang + (area.message ? 0 : area.hiddenNotice)
        width: area.width + 2 * Tokens.shadowOverhang; height: area.height + 2 * Tokens.shadowOverhang
        visible: false
        layer.enabled: true
        RectangularShadow { anchors { fill: parent; margins: Tokens.shadowOverhang } radius: Tokens.radiusL; offset.y: 10; blur: 60; color: Qt.alpha(Tokens.shadow, 0.6) }
        RectangularShadow { anchors { fill: parent; margins: Tokens.shadowOverhang } radius: Tokens.radiusL; offset.y: 4; blur: 12; color: Qt.alpha(Tokens.shadow, 0.2) }
    }
    Item {
        id: cutout
        anchors.fill: shadows
        visible: false
        layer.enabled: true
        Rectangle { anchors { fill: parent; margins: Tokens.shadowOverhang } radius: Tokens.radiusL }
    }
    MultiEffect { anchors.fill: shadows; source: shadows; maskEnabled: true; maskSource: cutout; maskInverted: true; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
    Rectangle {
        id: decoration
        x: area.shown.x - area.x; y: area.shown.y - area.y; width: area.shown.width; height: area.shown.height
        radius: Tokens.radiusL
        color: Tokens.overlay
        border { width: 1; color: Tokens.margin }
        clip: area.hiddenNotice > 0
        Item { id: contents; width: area.width; height: area.height; opacity: area.fades ? Math.max(0, Math.min(1, area.procedure * 1.6 - 0.4)) : 1 }
    }
}
