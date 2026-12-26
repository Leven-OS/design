// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import Design.Core
import org.kde.kirigami as Kirigami

Kirigami.Icon {
    id: icon
    // Reload after an icon set change, the library learns of it slightly later
    readonly property string pack: Settings.icons + Settings.dark
    property bool again: false
    onPackChanged: swap.restart()
    Timer { id: swap; interval: 500; onTriggered: { icon.again = true; icon.again = false } }
    property var sourceRef
    property int extent: 28
    property bool againstDark: false
    isMask: againstDark && pack !== "" && IconSets.darkGlyph(String(sourceRef || ""))
    color: isMask ? Tokens.darkAreas.text : "transparent"
    source: again ? "" : sourceRef || "application-x-executable"
    fallback: "application-x-executable"
    width: extent; height: extent
}
