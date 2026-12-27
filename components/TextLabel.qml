// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Text {
    property string styleName: "text"
    color: styleName === "male" ? Tokens.text2 : styleName === "quiet" ? Tokens.text3 : Tokens.text
    font.family: styleName === "headline" || styleName === "big" || styleName === "docTitle" ? Tokens.strongFont : Tokens.fontFamily
    font.pixelSize: styleName === "male" || styleName === "quiet" ? Tokens.fontSmall : styleName === "emphasis" ? Tokens.fontStrong : styleName === "headline" ? Tokens.fontHeading : styleName === "big" ? Tokens.fontLarge : styleName === "docTitle" ? Tokens.fontTitle : Tokens.fontText
    font.weight: styleName === "big" ? Tokens.weightLarge : styleName === "docTitle" ? Tokens.weightTitle : styleName === "emphasis" || styleName === "headline" ? Tokens.weightStrong : Tokens.weightText
    textFormat: Text.PlainText
}
