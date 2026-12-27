// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "launches.h"

int main(int argc, char **argv)
{
    // Name gives the app id and translation file; register C++ types in the hook
    return runApp(argc, argv, "gallery", "GalleryApp", [](QApplication &, QQmlApplicationEngine &) {});
}
