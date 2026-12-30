// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "settings.h"
#include "hue.h"
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonValue>
#include <QSaveFile>
#include <QStandardPaths>

using namespace Qt::StringLiterals;

static QString ours(const char *app) { return QStringLiteral(PROJECT_ID) + u'.' + QLatin1StringView(app); }

static const QJsonObject &defaults()
{
    static const QJsonObject v{
        {u"version"_s, Settings::Version},
        {u"dark"_s, true},
        {u"spaces"_s, true},
        {u"reduceMotion"_s, false},
        {u"contrast"_s, false},
        {u"tint"_s, u"mint"_s},
        {u"wallpaper"_s, QString()},
        {u"textFont"_s, u"sora"_s},
        {u"icons"_s, u"ours"_s},
        {u"transparency"_s, BoundTransparency.defaults},
        {u"blurring"_s, BoundBlur.defaults},
        {u"corners"_s, BoundCorners.defaults},
        {u"panelDock"_s, false},
        {u"panelAutohide"_s, false},
        {u"panelSize"_s, BoundPanelSize.defaults},
        {u"clockDate"_s, true},
        {u"clockSeconds"_s, false},
        {u"menuFrequent"_s, true},
        {u"snapping"_s, true},
        {u"snapAssist"_s, true},
        {u"tilingBar"_s, true},
        {u"shelfStays"_s, true},
        {u"clock12h"_s, false},
        {u"firstDayOfWeek"_s, 0},
        {u"nightTemperature"_s, 4000},
        {u"wallpaperFit"_s, u"crop"_s},
        {u"islandStrip"_s, false},
        {u"nightMode"_s, false},
        {u"driveAction"_s, u"ask"_s},
        {u"notificationTimeout"_s, 6},
        {u"clipboardHistory"_s, false},
        {u"doNotDisturb"_s, false},
        {u"doNotDisturbScheduled"_s, false},
        {u"doNotDisturbFrom"_s, 22 * 60},
        {u"doNotDisturbTo"_s, 7 * 60},
        {u"doNotDisturbLast"_s, QString()},
        {u"nightScheduled"_s, false},
        {u"nightFrom"_s, 20 * 60},
        {u"nightTo"_s, 7 * 60},
        {u"nightLast"_s, QString()},
        {u"themeScheduled"_s, false},
        {u"themeFrom"_s, 19 * 60},
        {u"themeTo"_s, 7 * 60},
        {u"themeLast"_s, QString()},
        {u"introDone"_s, false},
        {u"pinnedMenu"_s, QJsonArray{u"org.mozilla.firefox"_s, u"firefox_firefox"_s, u"firefox"_s, ours("files"), ours("store"), ours("photos"), ours("player"), ours("editor"), ours("pdf"),
                                      ours("calculator"), u"org.kde.kolourpaint"_s, u"org.kde.ark"_s, u"org.kde.konsole"_s, ours("screenshot"), ours("settings")}},
        {u"pinnedPanel"_s, QJsonArray{u"org.mozilla.firefox"_s, u"firefox_firefox"_s, u"firefox"_s, ours("files"), ours("store"), ours("photos"), ours("player")}},
    };
    return v;
}

static const QStringList &design()
{
    static const QStringList k{u"dark"_s, u"themeScheduled"_s, u"spaces"_s, u"reduceMotion"_s, u"contrast"_s, u"tint"_s, u"wallpaper"_s, u"textFont"_s, u"icons"_s, u"transparency"_s, u"blurring"_s, u"corners"_s,
                               u"panelDock"_s, u"panelAutohide"_s, u"panelSize"_s, u"clockDate"_s, u"clockSeconds"_s, u"menuFrequent"_s, u"snapping"_s, u"snapAssist"_s, u"tilingBar"_s, u"islandStrip"_s, u"shelfStays"_s, u"wallpaperFit"_s};
    return k;
}

static void upgrade(QJsonObject &o)
{
    const int version = o.value(u"version"_s).toInt();
    if (version >= Settings::Version)
        return;
    if (!o.value(u"wallpaper"_s).toString().isEmpty())
        o.insert(u"tint"_s, u"wallpaper"_s);
    static const QHash<QString, QString> standIns{{u"org.kde.dolphin"_s, ours("files")}, {u"org.kde.gwenview"_s, ours("photos")}, {u"org.kde.elisa"_s, ours("player")},
                                                 {u"org.kde.kate"_s, ours("editor")}, {u"org.kde.okular"_s, ours("pdf")}, {u"org.kde.kcalc"_s, ours("calculator")}};
    for (const QString &key : {u"pinnedMenu"_s, u"pinnedPanel"_s}) {
        if (!o.contains(key))
            continue;
        QJsonArray newer;
        const auto prior = o.value(key).toArray();
        for (const auto &v : prior) {
            const QString id = v.toString();
            const QJsonValue n = id == u"io.github.kolunmi.Bazaar"_s ? ours("store") : version < 2 ? standIns.value(id, id) : id;
            if (!newer.contains(n))
                newer << n;
        }
        o.insert(key, newer);
    }
    o.insert(u"version"_s, Settings::Version);
}

static bool read(const QString &path, QJsonObject &goal)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return false;
    const auto doc = QJsonDocument::fromJson(f.readAll());
    if (!doc.isObject() || doc.object().value(u"version"_s).toInt() < 1)
        return false;
    goal = doc.object();
    upgrade(goal);
    // Old file without the key means an existing user, no welcome
    if (!goal.contains(u"introDone"_s))
        goal.insert(u"introDone"_s, true);
    return true;
}

static void merge(QJsonObject &destination, const QJsonObject &co)
{
    for (auto it = co.constBegin(); it != co.constEnd(); ++it)
        destination.insert(it.key(), it.value());
}

QString Settings::path()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + u"/"_s + QStringLiteral(PROJECT_ID) + u"/settings.json"_s;
}

Settings::Settings(const QString &file, QObject *parent, bool readOnly)
    : QObject(parent), m_file(file), m_readOnly(readOnly)
{
    load();
    m_write.setSingleShot(true);
    m_write.setInterval(120);
    connect(&m_write, &QTimer::timeout, this, &Settings::save);
    m_reading.setSingleShot(true);
    m_reading.setInterval(30);
    connect(&m_reading, &QTimer::timeout, this, &Settings::loadChange);
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, &m_reading, qOverload<>(&QTimer::start));
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, &m_reading, qOverload<>(&QTimer::start));
    watch();
}

Settings::~Settings()
{
    if (!m_unsaved.isEmpty())
        save();
}

void Settings::watch()
{
    // Saving replaces the file, so re-establish the watch
    const QString folder = QFileInfo(m_file).absolutePath();
    if (!m_readOnly)
        QDir().mkpath(folder);
    if (QFileInfo::exists(folder) && !m_watcher.directories().contains(folder))
        m_watcher.addPath(folder);
    if (QFileInfo::exists(m_file) && !m_watcher.files().contains(m_file))
        m_watcher.addPath(m_file);
}

void Settings::loadChange()
{
    watch();
    QJsonObject newer = defaults(), loaded;
    // A foreign write may be partial or corrupt, keep values in memory
    if (!read(m_file, loaded))
        return;
    merge(newer, loaded);
    merge(newer, m_unsaved);
    if (newer == m_data)
        return;
    m_data = newer;
    Q_EMIT changed();
}

void Settings::load()
{
    m_data = defaults();
    if (!QFileInfo::exists(m_file))
        return;
    QJsonObject loaded;
    if (!read(m_file, loaded)) {
        // Never delete a corrupted file, set it aside and try the backup
        if (!m_readOnly) {
            qWarning("Settings are damaged, putting them aside: %s", qUtf8Printable(m_file));
            QFile::rename(m_file, m_file + u".poskozeno-"_s + QDateTime::currentDateTime().toString(u"yyyyMMdd-HHmmss"_s));
        }
        if (!read(m_file + u".backup"_s, loaded))
            return;
    }
    merge(m_data, loaded);
}

bool Settings::save()
{
    m_write.stop();
    QDir().mkpath(QFileInfo(m_file).absolutePath());
    // Someone else may have written meanwhile: keep their changes, add only ours
    QJsonObject onDisk;
    if (read(m_file, onDisk)) {
        merge(m_data, onDisk);
        merge(m_data, m_unsaved);
        QFile::remove(m_file + u".backup"_s);
        QFile::copy(m_file, m_file + u".backup"_s);
    }
    QSaveFile f(m_file);
    if (!f.open(QIODevice::WriteOnly) || f.write(QJsonDocument(m_data).toJson()) < 0 || !f.commit()) {
        qWarning("Could not save settings: %s", qUtf8Printable(f.errorString()));
        return false;
    }
    m_unsaved = {};
    watch();
    return true;
}

QStringList Settings::list(const QString &key) const
{
    QStringList s;
    const auto pole = m_data.value(key).toArray();
    for (const auto &v : pole)
        s << v.toString();
    return s;
}

QString Settings::palette() const
{
    if (tint() != u"wallpaper"_s)
        return tint();
    const QString savedLook = m_data.value(u"wallpaperPalette"_s).toString();
    if (!savedLook.isEmpty())
        return savedLook;
    // Only the wallpaper was written; read the image once, not on every query
    static QUrl latest;
    static QString result;
    if (latest != wallpaper()) {
        latest = wallpaper();
        result = picturePalette(latest.toLocalFile());
    }
    return result.isEmpty() ? u"mint"_s : result;
}

int Settings::number(const QString &key, Bound clamp) const
{
    return qBound(clamp.least, m_data.value(key).toInt(clamp.defaults), clamp.most);
}

void Settings::toggle(const QString &key, const QString &id)
{
    QStringList s = list(key);
    if (!s.removeOne(id))
        s << id;
    m_data.insert(key, QJsonArray::fromStringList(s));
    m_unsaved.insert(key, m_data.value(key));
    save();
    Q_EMIT changed();
}

void Settings::place(const QString &key, const QString &id, const QString &before)
{
    if (id.isEmpty() || id == before)
        return;
    QStringList s = list(key);
    s.removeAll(id);
    const int at = s.indexOf(before);
    s.insert(at < 0 ? s.size() : at, id);
    m_data.insert(key, QJsonArray::fromStringList(s));
    m_unsaved.insert(key, m_data.value(key));
    save();
    Q_EMIT changed();
}

void Settings::apply(const QString &key, const QVariant &value)
{
    const auto v = value.typeId() == QMetaType::QUrl ? QJsonValue(value.toUrl().toString()) : QJsonValue::fromVariant(value);
    // An unknown key is a typo, do not drop it silently
    if (!defaults().contains(key) || key == u"version"_s) {
        qWarning("Setting %s does not exist", qUtf8Printable(key));
        return;
    }
    if (m_data.value(key) == v)
        return;
    const auto put = [this](const QString &k, const QJsonValue &h) { m_data.insert(k, h); m_unsaved.insert(k, h); };
    put(key, v);
    if (key == u"wallpaper"_s) {
        // A custom image brings its colors, returning to ours restores them
        if (!v.toString().isEmpty()) {
            put(u"wallpaperPalette"_s, picturePalette(wallpaper().toLocalFile()));
            put(u"tint"_s, u"wallpaper"_s);
        } else if (tint() == u"wallpaper"_s) {
            put(u"tint"_s, defaults().value(u"tint"_s));
        }
    }
    if (!m_write.isActive())
        m_write.start();
    Q_EMIT changed();
}

bool Settings::defaultLook() const
{
    return std::all_of(design().begin(), design().end(), [this](const QString &k) { return m_data.value(k) == defaults().value(k); });
}

void Settings::restoreDefaultLook()
{
    for (const QString &k : design())
        apply(k, defaults().value(k).toVariant());
}
