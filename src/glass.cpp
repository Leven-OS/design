// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "glass.h"
#if __has_include(<KWindowEffects>)
#include <KWindowEffects>
#endif
#include <QPainterPath>

void Glass::blur(QQuickWindow *window, const QRectF &rectangle, qreal corner, bool clickOnlyHere)
{
    if (!window)
        return;
    QRegion area;
    if (corner > 0 && !rectangle.isEmpty()) {
        QPainterPath path;
        path.addRoundedRect(rectangle, corner, corner);
        area = QRegion(path.toFillPolygon().toPolygon());
    } else if (!rectangle.isEmpty()) {
        area = QRegion(rectangle.toAlignedRect());
    }
    write(window, area);
    if (clickOnlyHere)
        window->setMask(rectangle.isEmpty() ? QRegion(0, 0, 1, 1) : QRegion(rectangle.toAlignedRect()));
}

void Glass::blurCards(QQuickWindow *window, const QVariantList &rectangles, qreal corner)
{
    if (!window)
        return;
    QPainterPath path;
    for (const auto &o : rectangles)
        path.addRoundedRect(o.toRectF(), corner, corner);
    QRegion area;
    for (const auto &tvar : path.toFillPolygons())
        area |= QRegion(tvar.toPolygon());
    write(window, area);
}

void Glass::write(QQuickWindow *window, const QRegion &area)
{
    if (!m_areas.contains(window))
        connect(window, &QObject::destroyed, this, [this, window] { m_areas.remove(window); });
    m_areas.insert(window, area);
    use_it(window);
}

void Glass::use_it(QQuickWindow *window)
{
    const QRegion area = m_areas.value(window);
#if __has_include(<KWindowEffects>)
    KWindowEffects::enableBlurBehind(window, m_isOn && !area.isEmpty(), area);
#endif
    window->requestUpdate();
}

void Glass::turn_on(bool yes)
{
    if (yes == m_isOn)
        return;
    m_isOn = yes;
    const auto windows = m_areas.keys();
    for (auto *window : windows)
        use_it(window);
}
