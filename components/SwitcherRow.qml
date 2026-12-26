// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

CardRow {
    id: line
    property bool is_on
    signal change(bool yes)
    Switcher { anchors.verticalCenter: parent.verticalCenter; hintLabel: line.label; is_on: line.is_on; onToggled: yes => line.change(yes) }
}
