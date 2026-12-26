// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// Flathub app permissions in plain words, shared by Obchod and the install dialog
QtObject {
    // Permissions as [glyph, what, explanation]; onlyNew: omit that files are otherwise unreachable
    function permissions(smi, onlyNew) {
        const v = []
        if (smi.includes("system")) v.push(one.system)
        else if (smi.includes("files")) v.push(one.files)
        else { const s = smi.filter(x => folders[x]).map(x => folders[x]); if (s.length || !onlyNew) v.push(["folder", s.length ? qsTr("Your folders: %1").arg(s.join(", ")) : qsTr("Only files you open in it"), s.length ? "" : qsTr("It can't get to the others")]) }
        if (smi.includes("other")) v.push(one.other)
        for (const p of ["internet", "sound", "devices", "printing"]) if (smi.includes(p)) v.push(one[p])
        return v
    }
    readonly property var one: ({
        system: ["warnings", qsTr("Everything on the computer"), qsTr("It can also start other programs")],
        files: ["folder", qsTr("All your files"), qsTr("It can read and change them")],
        other: ["settings", qsTr("Settings of other apps"), qsTr("It can change some of them")],
        internet: ["internet", qsTr("Internet"), qsTr("It can send and receive data")],
        sound: ["microphone", qsTr("Sound and microphone"), ""],
        devices: ["camera", qsTr("Camera and other devices"), qsTr("Also printers, controllers and scanners")],
        printing: ["printer", qsTr("Printer"), ""]
    })
    readonly property var folders: ({ docs: qsTr("Documents"), pictures: qsTr("Pictures"), music: qsTr("Music"), videos: qsTr("Videos"), downloads: qsTr("Downloads"), area: qsTr("Desktop") })
}
