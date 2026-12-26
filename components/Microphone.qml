// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQml
import org.kde.plasma.private.volume as Pulse

// Who is listening to the microphone, and a switch for all
Item {
    id: microphone
    readonly property var listeners: [...new Set(streams.filter(p => !p.virtualStream && !internal.includes(p.deviceIndex)).map(p => p.client ? p.client.name : p.name))].filter(j => j).sort()
    readonly property bool je: sources.length > 0
    readonly property bool turnedOn: sources.some(z => !z.muted)
    function apply(yes) { for (const z of sources) z.muted = !yes }
    property var streams: []
    property var sources: []
    // Monitoring our own speakers is not a microphone
    property var internal: []

    Instantiator {
        model: Pulse.SourceOutputModel {}
        delegate: QtObject {
            required property var model
            readonly property var object: model.PulseObject
            Component.onCompleted: microphone.streams = microphone.streams.concat([object])
            Component.onDestruction: if (microphone) microphone.streams = microphone.streams.filter(p => p && p !== object)
        }
    }
    Instantiator {
        model: Pulse.SourceModel {}
        delegate: QtObject {
            required property var model
            readonly property var object: model.PulseObject
            readonly property bool isMonitor: String(object.name).endsWith(".monitor")
            Component.onCompleted: if (isMonitor) microphone.internal = microphone.internal.concat([object.index]); else microphone.sources = microphone.sources.concat([object])
            Component.onDestruction: if (microphone) microphone.sources = microphone.sources.filter(z => z && z !== object)
        }
    }
}
