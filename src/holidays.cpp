// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "holidays.h"
#include <KHolidays/HolidayRegion>
#include <QLocale>
#include <QTimeZone>

QString Holidays::name(const QDateTime &day)
{
    const auto territory = QTimeZone::systemTimeZone().territory();
    // UTC belongs to no country, KHolidays would guess one from the language
    const QString country = territory == QLocale::AnyTerritory || territory == QLocale::World ? QString() : QLocale::territoryToCode(territory);
    const QDate date = day.date();
    if (country != m_country || date.year() != m_year) {
        m_country = country;
        m_year = date.year();
        m_days.clear();
        const QString region = country.isEmpty() ? QString() : KHolidays::HolidayRegion::defaultRegionCode(country, QLocale().name());
        if (!region.isEmpty())
            for (const auto &h : KHolidays::HolidayRegion(region).rawHolidays(QDate(m_year, 1, 1), QDate(m_year, 12, 31)))
                if (h.dayType() == KHolidays::Holiday::NonWorkday && !m_days.contains(h.observedStartDate()))
                    m_days.insert(h.observedStartDate(), h.name());
    }
    return m_days.value(date);
}
