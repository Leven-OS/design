// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
.pragma library

// Strip accents and case so typing without diacritics matches
function simplify(text) { return String(text).normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase() }

// Every typed word must be somewhere in the text
function matches(text, query) {
    const t = simplify(text)
    return simplify(query).split(/\s+/).every(s => t.includes(s))
}
