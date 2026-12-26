// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Small dot distinguishing calendars etc., color is a palette name
Rectangle {
    property string tint
    width: 8; height: 8; radius: 4
    color: (Tokens.palettes[tint] || Tokens.palettes.stone)[Tokens.dark ? "dark" : "light"].is_on
}
