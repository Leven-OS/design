# design

The look of Leven OS: every shared element, colours, fonts, icons and wallpapers. Apps and the desktop take them from here and keep no copies.

| Path | Contents |
|---|---|
| `components/` | shared QML elements |
| `src/` | C++ part: settings, fonts, colours |
| `tokens.json` | colours, spacing, radii, fonts, motion; the only place for these values |
| `tokens.mjs` | checks the tokens and generates `Tokens.qml` and headers |

Rules: [1. Design system](https://github.com/Leven-OS/docs/blob/main/docs/specification/01-design-system.md). A change here shows in every app, so check several.

Part of [Leven OS](https://github.com/Leven-OS). GPL-3.0-or-later.
