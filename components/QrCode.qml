// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// QR code; always black on white, some phones cannot read it otherwise
Image {
    id: qr
    // Side in modules and the path, see squares() in the devices service
    property var code: null
    property string hintLabel
    readonly property int decoration: 4
    width: 232; height: width
    sourceSize { width: width * 2; height: height * 2 }
    Accessible.role: Accessible.Graphic
    Accessible.name: hintLabel
    source: {
        if (!code || !code.side) return ""
        const s = code.side + 2 * decoration
        return "data:image/svg+xml," + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${s} ${s}" shape-rendering="crispEdges"><rect width="${s}" height="${s}" fill="white"/><path transform="translate(${decoration} ${decoration})" d="${code.path}" fill="black"/></svg>`)
    }
}
