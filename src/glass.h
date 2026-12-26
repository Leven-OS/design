// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QHash>
#include <QObject>
#include <QQuickWindow>
#include <QVariant>

// Wallpaper blur under our windows
class Glass : public QObject
{
    Q_OBJECT
public:
    using QObject::QObject;
    // Blurred area and clickable region, clicks outside pass through
    Q_INVOKABLE void blur(QQuickWindow *window, const QRectF &rectangle, qreal corner, bool clickOnlyHere);
    // Several rounded cards in one window, clicking unchanged
    Q_INVOKABLE void blurCards(QQuickWindow *window, const QVariantList &rectangles, qreal corner);
    void turn_on(bool yes);
private:
    void write(QQuickWindow *window, const QRegion &area);
    void use_it(QQuickWindow *window);
    bool m_isOn = true;
    QHash<QQuickWindow *, QRegion> m_areas;
};
