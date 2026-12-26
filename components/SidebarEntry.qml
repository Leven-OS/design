// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Item in the left strip; in a narrow strip only the glyph with a tooltip
PushButton {
    id: entry
    property string character
    // Color icon instead of glyph, for places and folders
    property string icon
    // Colored dot instead of glyph, palette name
    property string dot
    quiet: true
    property string text
    property bool glyphOnly: false
    property int toRight: 0
    width: parent ? parent.width : 0; height: Tokens.sizeSidebarEntry
    corner: 0
    hintLabel: text; tooltip: glyphOnly
    Accessible.role: Accessible.PageTab
    Accessible.selected: chosen
    Loader { active: entry.icon !== ""; x: 18; anchors.verticalCenter: parent.verticalCenter; sourceComponent: Icon { sourceRef: entry.icon; extent: 22 } }
    Loader { active: entry.dot !== ""; x: 26; anchors.verticalCenter: parent.verticalCenter; sourceComponent: Dot { tint: entry.dot } }
    Character { visible: entry.icon === "" && entry.dot === ""; x: entry.glyphOnly ? (parent.width - width) / 2 : 20; anchors.verticalCenter: parent.verticalCenter; name: entry.character }
    TextLabel { visible: !entry.glyphOnly; x: 54; width: parent.width - x - Tokens.space2 - entry.toRight; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: entry.text; styleName: entry.chosen ? "emphasis" : "text" }
}
