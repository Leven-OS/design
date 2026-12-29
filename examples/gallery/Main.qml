// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later

// Every shared element in its states; a page name as argument opens that page
import QtQuick
import Design

AppWindow {
    id: window
    title: qsTr("Design gallery")
    sidebar: Tokens.sizeSidebarWidth
    defaults: Qt.size(1100, 760)
    minimumWidth: 760; minimumHeight: 480
    visible: true

    readonly property var parts: [["controls", "Controls", "advanced"], ["rows", "Rows and cards", "list"], ["feedback", "Feedback", "info"], ["type", "Type and colour", "textFont"], ["glyphs", "Glyphs", "grid"], ["motion", "Motion", "play"]]
    property string part: { const a = Qt.application.arguments[1]; return parts.some(p => p[0] === a) ? a : "controls" }

    component Glide: NumberAnimation { duration: Tokens.reduceMotion ? 0 : Tokens.durationLarge; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve }
    component Line: Flow { x: Tokens.space4; width: parent.width - 2 * x; padding: Tokens.space3; leftPadding: 0; spacing: Tokens.space3 }

    Column {
        width: window.sidebar; y: Tokens.space2
        Repeater {
            model: window.parts
            SidebarEntry {
                required property var modelData
                text: modelData[1]; character: modelData[2]
                chosen: window.part === modelData[0]
                onTapped: window.part = modelData[0]
            }
        }
    }

    Item {
        anchors { fill: parent; leftMargin: window.sidebar }

        CardPage {
            anchors.fill: parent; visible: window.part === "controls"
            headline: "Controls"
            Group {
                label: "Buttons"; first: true
                Line {
                    TextButton { main: true; text: "Save changes" }
                    TextButton { text: "Cancel" }
                    TextButton { character: "share"; text: "Share" }
                    TextButton { dangerous: true; text: "Delete permanently" }
                    TextButton { enabled: false; text: "Disabled" }
                    IconButton { character: "trash"; hintLabel: "Move to trash" }
                    IconButton { quiet: true; chosen: true; character: "paneRight"; hintLabel: "Side pane" }
                    IconButton { enabled: false; character: "back"; hintLabel: "Undo" }
                }
            }
            Group {
                label: "Choosing"
                Line {
                    Switching { options: [["month", "Month"], ["week", "Week"], ["list", "List"]]; value: "month"; onChosenCount: v => value = v }
                    Switching { options: [["list", "List", "list"], ["grid", "Grid", "grid"]]; value: "grid"; onChosenCount: v => value = v }
                    // A Flow aligns to the top, so give small controls the common height
                    Item { width: Tokens.sizeSwitcherWidth; height: Tokens.sizeControl; Switcher { anchors.centerIn: parent; hintLabel: "On"; is_on: true; onToggled: v => is_on = v } }
                    Item { width: Tokens.sizeSwitcherWidth; height: Tokens.sizeControl; Switcher { anchors.centerIn: parent; hintLabel: "Off"; onToggled: v => is_on = v } }
                    Item { width: 24; height: Tokens.sizeControl; TickBox { anchors.centerIn: parent; hintLabel: "Done"; checked: true; onToggled: v => checked = v } }
                    Item { width: 24; height: Tokens.sizeControl; TickBox { anchors.centerIn: parent; hintLabel: "Not done"; onToggled: v => checked = v } }
                    GrowingSearch { hint: "Search"; breadth: 240 }
                }
                SelectionRow { label: "Language"; picked: "en"; entries: [{ id: "en", label: "English" }, { id: "cs", label: "Čeština" }]; onChosenCount: id => picked = id }
                SliderRow { character: "sound"; label: "Volume"; valueText: sliderBar.value + " %"; sliderBar.value: 60; onChange: v => sliderBar.value = v }
            }
            Group {
                label: "Fields"
                Line {
                    Field { width: 220; hint: "Name" }
                    Field { width: 220; character: "searchField"; hint: "Search" }
                    Field { width: 220; text: "a/b"; error: true }
                    PasswordField { width: 220; hint: "Password" }
                    InputField { width: 454; hint: "Note" }
                }
                FieldRow { label: "Server address"; description: "For example dav.example.org"; hint: "Address" }
                FieldRow { label: "Name"; error: "A name can't contain a slash."; text: "a/b" }
            }
        }

        CardPage {
            anchors.fill: parent; visible: window.part === "rows"
            headline: "Rows and cards"
            StatusCard { character: "shield"; headline: "This computer is protected"; text: "Updated today at 9:14."; TextButton { text: "Check now" } }
            Group {
                label: "Rows"
                CardRow { character: "wifi"; label: "Wi-Fi"; description: "Home network"; value: "Connected"; further: true }
                SwitcherRow { character: "noBell"; label: "Do not disturb"; description: "Notifications stay in the list"; is_on: true; onChange: v => is_on = v }
                DetailRow { label: "System"; value: "Leven OS 26.12" }
                Explanation { headline: "Backups"; text: "A short explanation under a heading, only where the row alone is not clear." }
            }
            Group {
                label: "Tiles"
                Row {
                    x: Tokens.space4; topPadding: Tokens.space3; bottomPadding: Tokens.space3; spacing: Tokens.space3
                    StatusTile { width: 200; character: "wifi"; label: "Wi-Fi"; status: "Home network"; is_on: true; onTapped: is_on = !is_on }
                    StatusTile { width: 200; character: "bluetooth"; label: "Bluetooth"; status: "Off"; onTapped: is_on = !is_on }
                }
            }
        }

        CardPage {
            anchors.fill: parent; visible: window.part === "feedback"
            headline: "Feedback"
            Notice { kind: "error"; text: "The file could not be copied, there is no space on the disk." }
            Notice { kind: "warning"; text: "Two events can't be read. The files stay as they are." }
            Notice { kind: "success"; text: "Saved."; closable: false }
            Group {
                label: "Messages and questions"
                Line {
                    TextButton { text: "Message with Undo"; onTapped: message.notify("Deleted: Shopping", "Undo", () => {}) }
                    TextButton { text: "Error message"; onTapped: message.error("The printer does not answer.") }
                    TextButton { text: "Question"; onTapped: question.reveal() }
                    TextButton { text: "Small form"; onTapped: form.open_up() }
                    TextButton { id: more; text: "Menu"; onTapped: menu.reveal(more, 0, more.height + 4, "") }
                }
            }
            Group {
                label: "Progress and dots"
                Line {
                    Indicator { width: 300; ratio: 0.62 }
                    Dot { tint: "mint" } Dot { tint: "apricot" } Dot { tint: "blue" } Dot { tint: "purple" }
                }
            }
        }

        CardPage {
            anchors.fill: parent; visible: window.part === "type"
            headline: "Type and colour"
            Group {
                label: "Text styles"; first: true
                Repeater {
                    model: [["docTitle", "docTitle 38"], ["big", "big 28, page heading"], ["headline", "headline 18"], ["emphasis", "emphasis 14 medium"], ["text", "text 14, everything ordinary"], ["male", "male 13, detail"], ["quiet", "quiet 13, looked up only"]]
                    Item {
                        required property var modelData
                        width: parent.width; height: label.implicitHeight + Tokens.space3
                        TextLabel { id: label; x: Tokens.space4; anchors.verticalCenter: parent.verticalCenter; styleName: parent.modelData[0]; text: parent.modelData[1] }
                    }
                }
            }
            Group {
                label: "Colour roles"
                Line {
                    Repeater {
                        model: ["topSurface", "sidebarSurface", "overlay", "raised", "card", "button", "lowered", "activeField", "bar", "is_active", "chosenCount", "fill", "is_on", "accent", "closeAction", "error", "warning", "success", "text", "text2", "text3", "line"]
                        Column {
                            required property string modelData
                            width: 112; spacing: Tokens.space1
                            Rectangle { width: parent.width; height: 40; radius: Tokens.radiusM; color: Tokens[parent.modelData]; border { width: 1; color: Tokens.margin } }
                            TextLabel { styleName: "male"; text: parent.modelData }
                        }
                    }
                }
            }
        }

        CardPage {
            id: glyphPage
            anchors.fill: parent; visible: window.part === "glyphs"
            headline: "Glyphs"
            Character { id: probe; visible: false }
            Flow {
                width: parent.width; spacing: Tokens.space1
                Repeater {
                    model: [...new Set([...Object.keys(probe.paths), ...Object.keys(probe.isFilled)])].sort()
                    Column {
                        required property string modelData
                        width: 104; height: 68; spacing: Tokens.space1
                        Character { anchors.horizontalCenter: parent.horizontalCenter; name: parent.modelData; extent: 24 }
                        TextLabel { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; styleName: "male"; text: parent.modelData }
                    }
                }
            }
        }

        CardPage {
            id: motionPage
            anchors.fill: parent; visible: window.part === "motion"
            headline: "Motion"
            property bool moved: false
            beside: TextButton { main: true; character: "play"; text: "Play"; onTapped: motionPage.moved = !motionPage.moved }
            Repeater {
                model: [["Move: " + Tokens.durationSmall + " ms, small shifts", Tokens.durationSmall], ["Move: " + Tokens.durationMedium + " ms, panes, highlight", Tokens.durationMedium], ["Move: " + Tokens.durationLarge + " ms, a whole view", Tokens.durationLarge]]
                Group {
                    id: demo
                    required property var modelData
                    label: modelData[0]
                    Item {
                        width: parent.width; height: 56
                        Rectangle {
                            y: Tokens.space2; width: 40; height: 40; radius: Tokens.radiusM; color: Tokens.fill
                            x: motionPage.moved ? parent.width - width - Tokens.space4 : Tokens.space4
                            Behavior on x { NumberAnimation { duration: demo.modelData[1]; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve } }
                        }
                    }
                }
            }
        }

        Message { id: message; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Tokens.space5 } }
    }

    PopupMenu {
        id: menu
        z: 50
        entries: [{ text: "New tab", hotkey: "Ctrl+T", action: () => {} }, { text: "Show hidden files", isChecked: true, action: () => {} }, { text: "Paste", is_off: true, action: () => {} }, { text: "Move to trash", separated: true, action: () => {} }]
    }
    Dialog {
        id: question
        headline: "Empty the trash?"
        text: "Everything in the trash will be deleted. This can't be undone."
        buttonList: [{ text: "Cancel", action: () => {} }, { text: "Empty trash", destructive: true, action: () => {} }]
    }
    Form {
        id: form
        headline: "New folder"
        confirmButton: "Create"
        canConfirm: name.text !== ""
        Field { id: name; x: Tokens.space5; width: parent.width - 2 * x; hint: "Name" }
    }
}
