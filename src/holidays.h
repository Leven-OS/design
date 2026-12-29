// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QDate>
#include <QHash>
#include <QObject>

// Public holidays of the country the system time zone is in
class Holidays : public QObject
{
    Q_OBJECT
public:
    using QObject::QObject;
    Q_INVOKABLE QString name(const QDateTime &day);
private:
    QString m_country;
    int m_year = 0;
    QHash<QDate, QString> m_days;
};
