// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQml
import org.kde.plasma.private.volume as Pulse

// Audio outputs, or inputs, and volume of the active one
Item {
    id: sound
    property bool input: false
    property bool monitorActive: false
    readonly property var model: input ? sources : sinks
    property var output: null
    readonly property int loudness: output ? Math.min(100, Math.round(output.volume / Pulse.PulseAudio.NormalVolume * 100)) : 0
    readonly property bool isMuted: output === null || output.muted
    readonly property real level: monitor.available && !isMuted ? Math.max(0, Math.min(1, monitor.volume)) : 0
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

    Pulse.SinkModel { id: sinks }
    Pulse.SourceModel { id: sources }
    Pulse.VolumeMonitor { id: monitor; target: sound.input && sound.monitorActive ? sound.output : null }
    Instantiator {
        model: sound.model
        delegate: QtObject {
            required property var model
            readonly property var object: model.PulseObject
            // A monitor of our own speakers is not a microphone
            readonly property bool isUsed: model.Default === true && !String(object.name).endsWith(".monitor")
            onIsUsedChanged: if (isUsed) sound.output = object
            Component.onCompleted: if (isUsed) sound.output = object
            Component.onDestruction: if (sound && sound.output === object) sound.output = null
        }
    }
}
