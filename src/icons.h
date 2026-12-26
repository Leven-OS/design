// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QObject>
#include <QVariantList>

class Settings;

// Selectable icon sets, only installed ones are offered
class IconSets : public QObject
{
    Q_OBJECT
    // id, label and icon paths for preview
    Q_PROPERTY(QVariantList sets READ sets CONSTANT)
public:
    using QObject::QObject;
    static QVariantList sets();
    // Set name for the system; ours if the chosen one is missing
    static QString name(const Settings &n);
    // A dark gray glyph would vanish on a dark surface; sets fix colors in the image
    Q_INVOKABLE static bool darkGlyph(const QString &icon);
};
