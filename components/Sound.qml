// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQml
import org.kde.plasma.private.volume as Pulse

// Audio outputs and volume of the active one
Item {
    id: sound
    readonly property alias model: outputs
    property var output: null
    readonly property int loudness: output ? Math.min(100, Math.round(output.volume / Pulse.PulseAudio.NormalVolume * 100)) : 0
    readonly property bool isMuted: output === null || output.muted
    readonly property string character: isMuted || loudness === 0 ? "soundOff" : loudness < 50 ? "quieterSound" : "sound"
    // Dragging the slider unmutes
    function apply(percent) {
        if (!output) return
        const p = Math.max(0, Math.min(100, percent))
        if (output.muted && p > 0) output.muted = false
        output.volume = Math.round(p / 100 * Pulse.PulseAudio.NormalVolume)
    }
    function add(o) { apply(loudness + o) }
    function toggleMute() { if (output) output.muted = !output.muted }
    function selection(object) { object.default = true }

    Pulse.SinkModel { id: outputs }
    Instantiator {
        model: outputs
        delegate: QtObject {
            required property var model
            readonly property var object: model.PulseObject
            readonly property bool isUsed: model.Default === true
            onIsUsedChanged: if (isUsed) sound.output = object
            Component.onCompleted: if (isUsed) sound.output = object
            Component.onDestruction: if (sound && sound.output === object) sound.output = null
        }
    }
}
