// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include <QGuiApplication>
#include <QKeyEvent>
#include <QObject>

// Current input method; the focus ring shows only with the keyboard
class Controls : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool byKeyboard READ byKeyboard NOTIFY changed)
public:
    explicit Controls(QObject *parent) : QObject(parent) { qGuiApp->installEventFilter(this); }
    bool byKeyboard() const { return m_byKeyboard; }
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
