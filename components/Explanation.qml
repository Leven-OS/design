// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Column {
    id: explanation
    property string headline
    property string text
    x: Tokens.space4; width: parent ? parent.width - 2 * x : 0
    topPadding: Tokens.space4; bottomPadding: Tokens.space4; spacing: Tokens.space1
    TextLabel { styleName: "emphasis"; text: explanation.headline; width: parent.width; wrapMode: Text.WordWrap }
    TextLabel { visible: text !== ""; text: explanation.text; color: Tokens.text2; width: Math.min(parent.width, 560); wrapMode: Text.WordWrap }
}
