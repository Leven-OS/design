// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
class QGuiApplication;
class Settings;

// Common setup of shell and apps: font, translation, settings, blur for QML (Design.Core)
namespace Design {
Settings *prepare(QGuiApplication &app, const char *translator);
// Only for the font picker in Settings
void loadAllFonts();
}
