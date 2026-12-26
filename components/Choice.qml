// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

PushButton {
    id: option
    default property alias preview: frame.data
    property alias text: textLabel.text
    property int previewHeight: Tokens.sizePreviewHeight
    width: Tokens.sizePreviewWidth; height: previewHeight + 48
    hintLabel: text; backdrop: Tokens.card
    Accessible.role: Accessible.RadioButton
    Accessible.checkable: true
    Accessible.checked: chosen
    Item {
        anchors.fill: parent
        Cutout { id: frame; x: 10; y: 10; width: parent.width - 20; height: option.previewHeight }
        TextLabel {
            id: textLabel
            anchors { left: frame.left; right: frame.right; top: frame.bottom; topMargin: 8 }
            styleName: option.chosen ? "emphasis" : "text"; elide: Text.ElideRight
        }
    }
}
