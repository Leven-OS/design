// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QFileInfo>
#include <QGuiApplication>
#include <QObject>
#include <QScreen>
#include <QSettings>
#include "settings.h"

// Remembers window sizes for all our programs, used only by AppWindow.qml
class WindowMemory : public QObject
{
    Q_OBJECT
public:
    using QObject::QObject;
    Q_INVOKABLE QSize extent(QSize defaults, QSize smallest, int onTop) const
    {
        const QSize v = QSettings(file(), QSettings::IniFormat).value(QGuiApplication::applicationName(), defaults).toSize();
        const auto *o = QGuiApplication::primaryScreen();
        const QSize most = o ? o->size() - QSize(32, onTop) : v;
        return v.boundedTo(most).expandedTo(smallest);
    }
    Q_INVOKABLE void save(QSize v) const { QSettings(file(), QSettings::IniFormat).setValue(QGuiApplication::applicationName(), v); }
private:
    static QString file() { return QFileInfo(Settings::path()).absolutePath() + QStringLiteral("/windows.ini"); }
};
