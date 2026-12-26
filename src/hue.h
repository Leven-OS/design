// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QImage>
#include <QString>

// Palette matching an image: "t<hue>" from tokens.json or "stone"; empty if unreadable
QString picturePalette(const QString &file);
QString picturePalette(const QImage &image);
