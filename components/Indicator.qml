// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Progress bar: job progress or disk usage
Rectangle {
    id: indicator
    property real ratio
    property color tint: Tokens.accent
    width: parent ? parent.width : 0; height: 6; radius: 3; color: Tokens.is_active
    Accessible.role: Accessible.ProgressBar
    Accessible.name: Math.round(ratio * 100) + " %"
    // The empty part must be visible in high contrast
    Rectangle { visible: Tokens.contrast; anchors { fill: parent; margins: -2 } radius: 5; color: "transparent"; border { width: Tokens.frame; color: Tokens.margin } }
    Rectangle { width: Math.max(6, parent.width * Math.min(1, indicator.ratio)); height: parent.height; radius: 3; color: indicator.tint }
}
