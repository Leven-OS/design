// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "design.h"
#ifdef LEVEN_HOLIDAYS
#include "holidays.h"
#endif
#include "icons.h"
#include "settings.h"
#include "load-fonts.h"
#include "controls.h"
#include "window-memory.h"
#include "glass.h"
#if __has_include(<KLocalizedString>)
#include <KLocalizedString>
#endif
#include <QGuiApplication>
#include <QIcon>
#include <QQmlEngine>
#include <QTimer>
#include <QTranslator>
#ifdef __GLIBC__
#include <malloc.h>
#endif

using namespace Qt::StringLiterals;

void Design::loadAllFonts()
{
    for (const auto &s : FontSets) {
        loadFont(QString::fromLatin1(s.text));
        loadFont(QString::fromLatin1(s.accentFamily));
    }
}

Settings *Design::prepare(QGuiApplication &app, const char *translationName)
{
#ifdef __GLIBC__
    // Startup memory is kept by the C library; trimmed twice because some loads later
    for (const int za : {4'000, 15'000})
        QTimer::singleShot(za, &app, [] { malloc_trim(0); });
#endif

    // Shared components and platform libraries have their own translations
    for (const char *name : {"design", "services", "language", "programs", translationName}) {
        auto *translator = new QTranslator(&app);
        if (translator->load(QLocale(), QString::fromLatin1(name), u"_"_s, u":/translations"_s))
            app.installTranslator(translator);
    }

#if __has_include(<KLocalizedString>)
    // KDE libraries are translated only when a translation domain is set
    if (KLocalizedString::applicationDomain().isEmpty())
        KLocalizedString::setApplicationDomain("kio6");
#endif

    auto *settings = new Settings(Settings::path(), &app);
    const auto alignFont = [settings, &app, ted = QString()]() mutable {
        const QString id = settings->textFont();
        if (id == ted)
            return;
        ted = id;
        const auto *pack = fontSet(id);
        loadFont(QString::fromLatin1(pack->text));
        loadFont(QString::fromLatin1(pack->accentFamily));
        QFont textFont;
        textFont.setFamilies({QString::fromLatin1(pack->text), u"Noto Sans"_s});
        textFont.setPixelSize(14);
        app.setFont(textFont);
    };
    // Connected before the look so the font is loaded when QML asks
    QObject::connect(settings, &Settings::changed, &app, alignFont);
    auto first = alignFont;
    first();
    const auto alignIcons = [settings] { if (const auto j = IconSets::name(*settings); QIcon::themeName() != j) QIcon::setThemeName(j); };
    QObject::connect(settings, &Settings::changed, &app, alignIcons);
    alignIcons();
    auto *glass = new Glass(&app);
    const auto align = [=] { glass->turn_on(settings->blurring() > 0); };
    QObject::connect(settings, &Settings::changed, glass, align);
    align();
    qmlRegisterSingletonInstance("Design.Core", 1, 0, "Settings", settings);
    qmlRegisterSingletonInstance("Design.Core", 1, 0, "Glass", glass);
    qmlRegisterSingletonInstance("Design.Core", 1, 0, "IconSets", new IconSets(&app));
    qmlRegisterSingletonInstance("Design.Core", 1, 0, "WindowMemory", new WindowMemory(&app));
    qmlRegisterSingletonInstance("Design.Core", 1, 0, "Controls", new Controls(&app));
#ifdef LEVEN_HOLIDAYS
    qmlRegisterSingletonInstance("Design.Core", 1, 0, "Holidays", new Holidays(&app));
#endif
    return settings;
}
