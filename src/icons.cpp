// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "icons.h"
#include "settings.h"
#include <QIcon>
#include <QImage>
#include <QStandardPaths>
#include <QUrl>
#include <algorithm>

using namespace Qt::StringLiterals;

// Names match the wrappers in tools/icons/sets.sh
struct Pack { const char *id, *label, *darkSet, *lightSet; };
static const Pack Sets[]{
    {"whitesur", "WhiteSur", "WhiteSur-dark", "WhiteSur-light"},
    {"fluent", "Fluent", "Fluent-dark", "Fluent-light"},
    {"colloid", "Colloid", "Colloid-Dark", "Colloid-Light"},
    {"tela", "Tela", "Tela-dark", "Tela-light"},
    {"papirus", "Papirus", "Papirus-Dark", "Papirus-Light"},
};

static QString find(const QString &path) { return QStandardPaths::locate(QStandardPaths::GenericDataLocation, u"icons/"_s + path); }
static bool je(const char *pack) { return !find(QString::fromLatin1(pack) + u"/index.theme"_s).isEmpty(); }

QString IconSets::name(const Settings &n)
{
    const QString id = n.icons();
    for (const auto &s : Sets)
        if (id == QLatin1StringView(s.id) && je(s.darkSet) && je(s.lightSet))
            if (const QString wrapper = QStringLiteral(PROJECT_ID) + u"-"_s + id + (n.dark() ? u"-dark"_s : u"-light"_s); !find(wrapper + u"/index.theme"_s).isEmpty())
                return wrapper;
    if (!n.dark())
        if (const QString light = QStringLiteral(PROJECT_ID) + u"-light"_s; !find(light + u"/index.theme"_s).isEmpty())
            return light;
    return QStringLiteral(PROJECT_ID);
}

bool IconSets::darkGlyph(const QString &icon)
{
    if (icon.isEmpty() || icon.contains(u'/'))
        return false;
    const QImage o = QIcon::fromTheme(icon).pixmap(32, 32).toImage().convertToFormat(QImage::Format_ARGB32);
    int shown = 0;
    for (int y = 0; y < o.height(); ++y)
        for (int x = 0; x < o.width(); ++x) {
            const QRgb b = o.pixel(x, y);
            if (qAlpha(b) < 128)
                continue;
            ++shown;
            const int best = std::max({qRed(b), qGreen(b), qBlue(b)});
            if (best > 120 || best - std::min({qRed(b), qGreen(b), qBlue(b)}) > 24)
                return false;
        }
    return shown > 0;
}

QVariantList IconSets::sets()
{
    QVariantList v;
    const auto add = [&v](const QString &id, const QString &label, const QString &folder, const QStringList &looks) {
        QVariantList preview;
        for (const auto &i : {u"folder"_s, u"internet-web-browser"_s, u"multimedia-photo-viewer"_s, u"accessories-calculator"_s, u"preferences-system"_s})
            for (const auto &p : looks)
                if (const auto c = find((p.startsWith(u"/colored") ? QStringLiteral(PROJECT_ID) + u"-"_s + id + u"-dark"_s : folder) + p.arg(i)); !c.isEmpty()) {
                    preview << QUrl::fromLocalFile(c);
                    break;
                }
        v << QVariantMap{{u"id"_s, id}, {u"label"_s, label}, {u"preview"_s, preview}};
    };
    add(u"ours"_s, u"Leven"_s, QStringLiteral(PROJECT_ID), {u"/96/%1.png"_s});
    for (const auto &s : Sets)
        if (je(s.darkSet) && je(s.lightSet))
            add(QString::fromLatin1(s.id), QString::fromLatin1(s.label), QString::fromLatin1(s.darkSet),
                   {u"/colored/%1.svg"_s, u"/apps/scalable/%1.svg"_s, u"/places/scalable/%1.svg"_s, u"/categories/scalable/%1.svg"_s, u"/scalable/apps/%1.svg"_s, u"/scalable/places/%1.svg"_s, u"/scalable/categories/%1.svg"_s, u"/64x64/apps/%1.svg"_s, u"/64x64/places/%1.svg"_s});
    return v;
}
