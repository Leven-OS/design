// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QDrag>
#ifdef LEVEN_SHELL
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#endif
#include <QGuiApplication>
#include <QImage>
#include <QKeyEvent>
#include <QMimeData>
#include <QObject>
#include <QPointer>
#include <QQuickItem>
#include <QQuickWindow>
#include <QWindow>

// Current input method (the focus ring shows only with the keyboard) and system drags
class Controls : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool byKeyboard READ byKeyboard NOTIFY changed)
public:
    explicit Controls(QObject *parent) : QObject(parent) { qGuiApp->installEventFilter(this); }
    bool byKeyboard() const { return m_byKeyboard; }
    // The shell draws the layout menu; if it is not running, just maximize
    Q_INVOKABLE void tiling(QWindow *window)
    {
#ifdef LEVEN_SHELL
        const QString shell = QStringLiteral(PROJECT_ID ".Shell");
        auto m = QDBusMessage::createMethodCall(shell, QStringLiteral("/Shell"), shell, QStringLiteral("tiling"));
        m.setAutoStartService(false);
        auto *waiting = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(m, 2000), this);
        connect(waiting, &QDBusPendingCallWatcher::finished, this, [waiting, w = QPointer(window)] {
            if (waiting->isError() && w)
                w->visibility() == QWindow::Maximized ? w->showNormal() : w->showMaximized();
            waiting->deleteLater();
        });
#else
        window->visibility() == QWindow::Maximized ? window->showNormal() : window->showMaximized();
#endif
    }
    bool eventFilter(QObject *, QEvent *u) override
    {
        if (u->type() == QEvent::MouseButtonPress || u->type() == QEvent::TouchBegin) {
            apply(false);
        } else if (u->type() == QEvent::KeyPress) {
            const int k = static_cast<QKeyEvent *>(u)->key();
            // A lone Ctrl or Shift is also held while clicking
            if (k != Qt::Key_Control && k != Qt::Key_Shift && k != Qt::Key_Alt && k != Qt::Key_Meta && k != Qt::Key_AltGr)
                apply(true);
        }
        return false;
    }
    // Run from C++: the dragged element may be destroyed while the drag lasts
    Q_INVOKABLE void drag(QQuickItem *origin, const QVariantMap &mime, const QImage &picture, const QPointF &hotSpot, int actions)
    {
        if (!origin || !origin->window())
            return;
        auto *data = new QMimeData;
        for (auto i = mime.begin(); i != mime.end(); ++i)
            data->setData(i.key(), i.value().toString().toUtf8());
        // Queued, a drag has its own event loop
        QMetaObject::invokeMethod(this, [origin = QPointer(origin), data, picture, hotSpot, actions] {
            if (!origin || !origin->window()) {
                delete data;
                return;
            }
            auto *d = new QDrag(origin->window());
            origin->ungrabMouse();
            d->setMimeData(data);
            d->setPixmap(QPixmap::fromImage(picture));
            d->setHotSpot(hotSpot.toPoint());
            d->exec(Qt::DropActions(actions), Qt::CopyAction);
        }, Qt::QueuedConnection);
    }
Q_SIGNALS:
    void changed();
private:
    void apply(bool yes)
    {
        if (m_byKeyboard == yes)
            return;
        m_byKeyboard = yes;
        Q_EMIT changed();
    }
    bool m_byKeyboard = false;
};
