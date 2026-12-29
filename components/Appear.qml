// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Small things appear with a short shift and a fade; give the item a Translate and pass it
ParallelAnimation {
    id: appear
    required property Item item
    required property Translate shift
    // Negative comes from above
    property int from: -Tokens.entranceOffset
    NumberAnimation { target: appear.item; property: "opacity"; from: 0; to: 1; duration: Tokens.durationSmall }
    NumberAnimation { target: appear.shift; property: "y"; from: appear.from; to: 0; duration: Tokens.durationSmall; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.entranceCurve }
}
