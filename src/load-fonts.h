// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "fonts.h"
#include <QFontDatabase>
#include <QSet>
#include <QStandardPaths>

// For programs and the decoration; unknown name = default font
inline const FontSet *fontSet(const QString &id)
{
    for (const auto &s : FontSets)
        if (id == QLatin1StringView(s.id))
            return &s;
    return FontSets;
}

// Fonts live in share/fonts
inline void loadFont(const QString &household)
{
    static QSet<QString> loaded;
    if (loaded.contains(household))
        return;
    loaded.insert(household);
    for (const auto fontWeight : {200, 400, 500}) {
        const QString file = QString(household).remove(QLatin1Char(' ')) + QStringLiteral("-%1.ttf").arg(fontWeight);
        const QString path = QStandardPaths::locate(QStandardPaths::GenericDataLocation, QStringLiteral("fonts/") + QStringLiteral(PROJECT_ID) + QLatin1Char('/') + file);
        if (path.isEmpty() || QFontDatabase::addApplicationFont(path) < 0)
            qWarning("Font %s did not load", qUtf8Printable(file));
    }
}
