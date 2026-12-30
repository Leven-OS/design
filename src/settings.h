// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "bounds.h"
#include <QFileSystemWatcher>
#include <QJsonObject>
#include <QObject>
#include <QStringList>
#include <QTimer>
#include <QUrl>

// One readable versioned JSON file, written atomically, shared by shell and Settings
class Settings : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QStringList pinnedMenu READ pinnedMenu NOTIFY changed)
    Q_PROPERTY(QStringList pinnedPanel READ pinnedPanel NOTIFY changed)
    Q_PROPERTY(bool dark READ dark NOTIFY changed)
    Q_PROPERTY(bool spaces READ spaces NOTIFY changed)
    Q_PROPERTY(bool reduceMotion READ reduceMotion NOTIFY changed)
    Q_PROPERTY(bool contrast READ contrast NOTIFY changed)
    Q_PROPERTY(QString tint READ tint NOTIFY changed)
    // Actual color set; for "match the wallpaper" the one matching the image
    Q_PROPERTY(QString palette READ palette NOTIFY changed)
    Q_PROPERTY(QString wallpaperPalette READ wallpaperPalette NOTIFY changed)
    // Empty = by color
    Q_PROPERTY(QUrl wallpaper READ wallpaper NOTIFY changed)
    Q_PROPERTY(QString textFont READ textFont NOTIFY changed)
    Q_PROPERTY(QString icons READ icons NOTIFY changed)
    Q_PROPERTY(int transparency READ transparency NOTIFY changed)
    Q_PROPERTY(int blurring READ blurring NOTIFY changed)
    Q_PROPERTY(int corners READ corners NOTIFY changed)
    // Panel: dock = only as wide as needed, centered
    Q_PROPERTY(bool panelDock READ panelDock NOTIFY changed)
    Q_PROPERTY(bool panelAutohide READ panelAutohide NOTIFY changed)
    Q_PROPERTY(int panelSize READ panelSize NOTIFY changed)
    Q_PROPERTY(bool clockDate READ clockDate NOTIFY changed)
    Q_PROPERTY(bool clockSeconds READ clockSeconds NOTIFY changed)
    Q_PROPERTY(bool clock12h READ clock12h NOTIFY changed)
    // 0 = by locale, 1 = Monday, 7 = Sunday
    Q_PROPERTY(int firstDayOfWeek READ firstDayOfWeek NOTIFY changed)
    Q_PROPERTY(bool menuFrequent READ menuFrequent NOTIFY changed)
    Q_PROPERTY(bool snapping READ snapping NOTIFY changed)
    Q_PROPERTY(bool snapAssist READ snapAssist NOTIFY changed)
    Q_PROPERTY(bool tilingBar READ tilingBar NOTIFY changed)
    Q_PROPERTY(bool shelfStays READ shelfStays NOTIFY changed)
    Q_PROPERTY(int nightTemperature READ nightTemperature NOTIFY changed)
    Q_PROPERTY(QString wallpaperFit READ wallpaperFit NOTIFY changed)
    // The island never expands itself, only a strip remains at the top edge
    Q_PROPERTY(bool islandStrip READ islandStrip NOTIFY changed)
    Q_PROPERTY(bool clipboardHistory READ clipboardHistory NOTIFY changed)
    Q_PROPERTY(bool doNotDisturb READ doNotDisturb NOTIFY changed)
    Q_PROPERTY(bool doNotDisturbScheduled READ doNotDisturbScheduled NOTIFY changed)
    Q_PROPERTY(int doNotDisturbFrom READ doNotDisturbFrom NOTIFY changed)
    Q_PROPERTY(int doNotDisturbTo READ doNotDisturbTo NOTIFY changed)
    Q_PROPERTY(bool nightScheduled READ nightScheduled NOTIFY changed)
    Q_PROPERTY(int nightFrom READ nightFrom NOTIFY changed)
    Q_PROPERTY(int nightTo READ nightTo NOTIFY changed)
    Q_PROPERTY(bool themeScheduled READ themeScheduled NOTIFY changed)
    Q_PROPERTY(int themeFrom READ themeFrom NOTIFY changed)
    Q_PROPERTY(int themeTo READ themeTo NOTIFY changed)
    Q_PROPERTY(bool nightMode READ nightMode NOTIFY changed)
    Q_PROPERTY(QString driveAction READ driveAction NOTIFY changed)
    Q_PROPERTY(int notificationTimeout READ notificationTimeout NOTIFY changed)
    Q_PROPERTY(bool defaultLook READ defaultLook NOTIFY changed)
public:
    // readOnly: never writes to disk, for the decoration; the shell owns the file
    explicit Settings(const QString &file, QObject *parent = nullptr, bool readOnly = false);
    ~Settings() override;
    static QString path();

    QStringList pinnedMenu() const { return list(QStringLiteral("pinnedMenu")); }
    QStringList pinnedPanel() const { return list(QStringLiteral("pinnedPanel")); }
    bool dark() const { return m_data.value(QStringLiteral("dark")).toBool(true); }
    bool spaces() const { return m_data.value(QStringLiteral("spaces")).toBool(true); }
    bool contrast() const { return m_data.value(QStringLiteral("contrast")).toBool(false); }
    bool reduceMotion() const { return m_data.value(QStringLiteral("reduceMotion")).toBool(false); }
    QString tint() const { return m_data.value(QStringLiteral("tint")).toString(); }
    QString palette() const;
    QString wallpaperPalette() const { return m_data.value(QStringLiteral("wallpaperPalette")).toString(); }
    QUrl wallpaper() const { return QUrl(m_data.value(QStringLiteral("wallpaper")).toString()); }
    QString icons() const { return m_data.value(QStringLiteral("icons")).toString(); }
    QString textFont() const { return m_data.value(QStringLiteral("textFont")).toString(); }
    int transparency() const { return number(QStringLiteral("transparency"), BoundTransparency); }
    int blurring() const { return number(QStringLiteral("blurring"), BoundBlur); }
    int corners() const { return number(QStringLiteral("corners"), BoundCorners); }
    bool panelDock() const { return yes(QStringLiteral("panelDock"), false); }
    bool panelAutohide() const { return yes(QStringLiteral("panelAutohide"), false); }
    int panelSize() const { return number(QStringLiteral("panelSize"), BoundPanelSize); }
    bool clockDate() const { return yes(QStringLiteral("clockDate"), true); }
    bool clockSeconds() const { return yes(QStringLiteral("clockSeconds"), false); }
    bool clock12h() const { return yes(QStringLiteral("clock12h"), false); }
    int firstDayOfWeek() const { return m_data.value(QStringLiteral("firstDayOfWeek")).toInt(0); }
    bool menuFrequent() const { return yes(QStringLiteral("menuFrequent"), true); }
    bool snapping() const { return yes(QStringLiteral("snapping"), true); }
    bool snapAssist() const { return yes(QStringLiteral("snapAssist"), true); }
    bool tilingBar() const { return yes(QStringLiteral("tilingBar"), true); }
    bool shelfStays() const { return yes(QStringLiteral("shelfStays"), true); }
    int nightTemperature() const { return qBound(1700, m_data.value(QStringLiteral("nightTemperature")).toInt(4000), 6500); }
    QString wallpaperFit() const { return m_data.value(QStringLiteral("wallpaperFit")).toString(QStringLiteral("crop")); }
    bool islandStrip() const { return yes(QStringLiteral("islandStrip"), false); }
    bool clipboardHistory() const { return yes(QStringLiteral("clipboardHistory"), false); }
    bool doNotDisturb() const { return yes(QStringLiteral("doNotDisturb"), false); }
    // Time schedule, minutes from midnight
    bool doNotDisturbScheduled() const { return yes(QStringLiteral("doNotDisturbScheduled"), false); }
    int doNotDisturbFrom() const { return minute(QStringLiteral("doNotDisturbFrom"), 22 * 60); }
    int doNotDisturbTo() const { return minute(QStringLiteral("doNotDisturbTo"), 7 * 60); }
    bool nightScheduled() const { return yes(QStringLiteral("nightScheduled"), false); }
    int nightFrom() const { return minute(QStringLiteral("nightFrom"), 20 * 60); }
    int nightTo() const { return minute(QStringLiteral("nightTo"), 7 * 60); }
    bool themeScheduled() const { return yes(QStringLiteral("themeScheduled"), false); }
    int themeFrom() const { return minute(QStringLiteral("themeFrom"), 19 * 60); }
    int themeTo() const { return minute(QStringLiteral("themeTo"), 7 * 60); }
    QJsonValue value(const QString &key) const { return m_data.value(key); }
    bool nightMode() const { return yes(QStringLiteral("nightMode"), false); }
    bool introDone() const { return yes(QStringLiteral("introDone"), false); }
    QString driveAction() const { return m_data.value(QStringLiteral("driveAction")).toString(QStringLiteral("ask")); }
    int notificationTimeout() const { return qBound(3, m_data.value(QStringLiteral("notificationTimeout")).toInt(6), 30); }
    bool defaultLook() const;

    Q_INVOKABLE void apply(const QString &key, const QVariant &value);
    Q_INVOKABLE void restoreDefaultLook();
    Q_INVOKABLE void toggleMenu(const QString &id) { toggle(QStringLiteral("pinnedMenu"), id); }
    Q_INVOKABLE void togglePanel(const QString &id) { toggle(QStringLiteral("pinnedPanel"), id); }
    // Pins before the given one, at the end without it; a pinned one moves there
    Q_INVOKABLE void placeInMenu(const QString &id, const QString &before) { place(QStringLiteral("pinnedMenu"), id, before); }
    Q_INVOKABLE void placeOnPanel(const QString &id, const QString &before) { place(QStringLiteral("pinnedPanel"), id, before); }
    static constexpr int Version = 4;
Q_SIGNALS:
    void changed();
private:
    QStringList list(const QString &key) const;
    int number(const QString &key, Bound clamp) const;
    int minute(const QString &key, int defaults) const { const int m = m_data.value(key).toInt(defaults); return m >= 0 && m < 1440 ? m : defaults; }
    bool yes(const QString &key, bool defaults) const { return m_data.value(key).toBool(defaults); }
    void toggle(const QString &key, const QString &id);
    void place(const QString &key, const QString &id, const QString &before);
    void load();
    void loadChange();
    void watch();
    bool save();
    QString m_file;
    bool m_readOnly;
    QJsonObject m_data, m_unsaved;
    QFileSystemWatcher m_watcher;
    QTimer m_write, m_reading;
};
