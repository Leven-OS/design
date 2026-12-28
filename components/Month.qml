// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import Design.Core

// Month view with holidays, used by side panel, desktop widget and the Calendar app
Item {
    id: cast
    property date today: new Date()
    property bool loose: false
    // Days with events: { "2027-01-12": … }
    property var days: ({})
    signal picked()
    function key(d) { return Qt.formatDate(d, "yyyy-MM-dd") }
    property int year: today.getFullYear()
    property int month: today.getMonth()
    property date chosenOne: today
    readonly property var localTime: Qt.locale()
    implicitHeight: column.height
    function goToToday() { year = today.getFullYear(); month = today.getMonth(); chosenOne = today }
    function offset(o) { const d = new Date(year, month + o, 1); year = d.getFullYear(); month = d.getMonth() }
    function same(a, b) { return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate() }
    // Czech holidays, Easter by Gauss algorithm
    readonly property bool czech: localTime.name === "cs_CZ"
    function holiday(d) {
        if (!czech) return ""
        const fixed = { "1.1": "Den obnovy samostatného českého státu", "1.5": "Svátek práce", "8.5": "Den vítězství", "5.7": "Den slovanských věrozvěstů Cyrila a Metoděje", "6.7": "Den upálení mistra Jana Husa",
            "28.9": "Den české státnosti", "28.10": "Den vzniku samostatného československého státu", "17.11": "Den boje za svobodu a demokracii", "24.12": "Štědrý den", "25.12": "1. svátek vánoční", "26.12": "2. svátek vánoční" }
        const p = fixed[d.getDate() + "." + (d.getMonth() + 1)]
        if (p) return p
        const r = d.getFullYear(), a = r % 19, b = Math.floor(r / 100), c = r % 100, e = (19 * a + b - Math.floor(b / 4) - Math.floor((b - Math.floor((b + 8) / 25) + 1) / 3) + 15) % 30
        const f = (32 + 2 * (b % 4) + 2 * Math.floor(c / 4) - e - c % 4) % 7, g = Math.floor((a + 11 * e + 22 * f) / 451), n = e + f - 7 * g + 114
        const sunday = new Date(r, Math.floor(n / 31) - 1, n % 31 + 1)
        return same(d, new Date(sunday.getFullYear(), sunday.getMonth(), sunday.getDate() - 2)) ? "Velký pátek" : same(d, new Date(sunday.getFullYear(), sunday.getMonth(), sunday.getDate() + 1)) ? "Velikonoční pondělí" : ""
    }
    Column {
        id: column
        width: parent.width
        Bar {
            width: parent.width
            color: cast.loose ? "transparent" : Tokens.bar
            text: { const m = cast.localTime.standaloneMonthName(cast.month); return m.charAt(0).toUpperCase() + m.slice(1) + " " + cast.year }
            Row {
                anchors { right: parent.right; rightMargin: Tokens.space3; verticalCenter: parent.verticalCenter }
                IconButton { tooltip: false; extent: 14; character: "toLeft"; hintLabel: qsTr("Previous month"); onTapped: cast.offset(-1) }
                IconButton { tooltip: false; extent: 14; character: "toRight"; hintLabel: qsTr("Next month"); onTapped: cast.offset(1) }
            }
        }
        Item { width: 1; height: Tokens.space2 }
        Grid {
            id: grid
            x: Tokens.space2; columns: 7
            readonly property int breadth: Math.floor((cast.width - 2 * Tokens.space2) / 7)
            readonly property int weekStart: Settings.firstDayOfWeek > 0 ? Settings.firstDayOfWeek : cast.localTime.firstDayOfWeek
            readonly property date beginning: { const p = new Date(cast.year, cast.month, 1); return new Date(cast.year, cast.month, 1 - (p.getDay() - weekStart + 7) % 7) }
            Repeater {
                model: 7
                TextLabel { required property int index; width: grid.breadth; height: 28; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; styleName: "male"; text: cast.localTime.standaloneDayName((grid.weekStart + index) % 7, Locale.ShortFormat) }
            }
            Repeater {
                model: 42
                Item {
                    id: den
                    required property int index
                    readonly property date dayDate: new Date(grid.beginning.getFullYear(), grid.beginning.getMonth(), grid.beginning.getDate() + index)
                    readonly property bool isToday: cast.same(dayDate, cast.today)
                    readonly property bool isThisMonth: dayDate.getMonth() === cast.month
                    width: grid.breadth; height: 36
                    PushButton {
                        anchors.centerIn: parent; width: Math.min(48, grid.breadth); height: 34
                        activeFocusOnTab: false
                        main: den.isToday; quiet: true; chosen: !den.isToday && cast.same(den.dayDate, cast.chosenOne)
                        hintLabel: den.dayDate.toLocaleDateString(cast.localTime, "d. MMMM")
                        onTapped: { cast.chosenOne = den.dayDate; if (!den.isThisMonth) { cast.year = den.dayDate.getFullYear(); cast.month = den.dayDate.getMonth() } cast.picked() }
                        TextLabel { anchors.centerIn: parent; text: den.dayDate.getDate(); styleName: den.isToday ? "emphasis" : "text"; color: den.isToday ? Tokens.fillText : Tokens.text; opacity: den.isThisMonth ? 1 : 0.4; font.features: ({ "tnum": 1 }) }
                        // Colored dot is a holiday, neutral an event
                        Row {
                            visible: den.isThisMonth; spacing: 3
                            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 2 }
                            Rectangle { visible: cast.holiday(den.dayDate) !== ""; width: 4; height: 4; radius: 2; color: den.isToday ? Tokens.fillText : Tokens.accent }
                            Rectangle { visible: !!cast.days && !!cast.days[cast.key(den.dayDate)]; width: 4; height: 4; radius: 2; color: den.isToday ? Tokens.fillText : Tokens.text2 }
                        }
                    }
                }
            }
        }
        TextLabel { x: Tokens.space4; width: parent.width - 2 * x; height: visible ? 32 : Tokens.space2; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight; color: Tokens.text2; readonly property string s: cast.holiday(cast.chosenOne); visible: s !== ""; text: cast.chosenOne.toLocaleDateString(cast.localTime, "d. MMMM") + ": " + s }
    }
}
