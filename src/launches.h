// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "design.h"
#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQuickWindow>

// Common app start: one hook registers types before Main.qml, another runs before QApplication
template<typename Preparation>
int runApp(int argc, char **argv, const char *name, const char *module, Preparation preparation, void (*beforehand)() = nullptr, const char *window = "Main")
{
    QQuickWindow::setDefaultAlphaBuffer(true);
    if (beforehand)
        beforehand();
    QApplication app(argc, argv);
    const QString id = QStringLiteral(PROJECT_ID ".") + QLatin1String(name);
    app.setApplicationName(id);
    app.setDesktopFileName(id);
    Design::prepare(app, name);
    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral("qrc:/"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    preparation(app, engine);
    engine.loadFromModule(module, window);
    return app.exec();
}
