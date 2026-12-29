// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// Free part of a window's own header: drag moves the window, double click maximizes it
Item {
    id: handle
    readonly property var window: Window.window
    DragHandler { target: null; acceptedDevices: PointerDevice.AllDevices; onActiveChanged: if (active) handle.window.startSystemMove() }
    TapHandler { onDoubleTapped: { if (handle.window.visibility === Window.Maximized) handle.window.showNormal(); else handle.window.showMaximized() } }
}
