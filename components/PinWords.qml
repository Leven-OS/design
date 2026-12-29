// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// What the PIN module asks and says, in the user's language
QtObject {
    function asks(question) { return String(question || "").startsWith("PIN") }
    function say(text) {
        const locked = /locked for (\d+) more minute/.exec(text || "")
        if (locked) return qsTr("Too many wrong PINs. Try again in %1 min.").arg(locked[1])
        if (text === "Linux Hello is not available. Use your account password.") return qsTr("The PIN can't be used now. Use your password.")
        if (text === "Wrong PIN.") return qsTr("Wrong PIN.")
        return text
    }
}
