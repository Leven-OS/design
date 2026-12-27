# Leven OS design system

The look and behaviour of Leven OS: rules, shared elements, tokens, fonts, icons, wallpapers and runnable examples. Apps and the desktop take everything from here and keep no copies.

![A finished app built from the system](docs/images/app-calendar.jpg)

## Build something with it

Give an agent this, with your own last paragraph:

```text
Build a Leven OS app with the Leven OS design system (https://github.com/Leven-OS/design).
Read AGENTS.md there first and follow its reading order. Start from examples/starter.
Use only the shared elements and tokens. Before you report it as done, go through
docs/10-review.md and attach screenshots in dark, light, small and 150 % text.

The app: <what it is for, who uses it, the three things they do most>
```

## Read

| # | Document | What it answers |
|---|---|---|
| 1 | [Principles](docs/01-principles.md) | what the system should feel like and what wins when two goals clash |
| 2 | [Visual language](docs/02-visual.md) | colour roles, type, spacing, corners, depth, icons, contrast |
| 3 | [Motion](docs/03-motion.md) | when something moves, how long, along which curve |
| 4 | [Interaction](docs/04-interaction.md) | states, keyboard, menus, undo, drag, window sizes, accessibility |
| 5 | [Words](docs/05-writing.md) | how the interface talks |
| 6 | [Elements](docs/06-components.md) | every shared element with its properties |
| 7 | [Patterns](docs/07-patterns.md) | code recipes for whole parts of an app, and known traps |
| 8 | [New app](docs/08-new-app.md) | from an empty folder to a running app |
| 9 | [Research](docs/09-research.md) | what other systems do, what was measured, what was rejected |
| 10 | [Review](docs/10-review.md) | the checklist before anything counts as done |

## Run the examples

Needs Qt 6.8+, KDE Frameworks 6.10+ and [platform](https://github.com/Leven-OS/platform) (fetched automatically).

```bash
cmake -S . -B build -G Ninja -DEXAMPLES=ON
cmake --build build --target leven-example-starter leven-example-gallery
./build/leven-example-gallery          # or: controls, rows, feedback, type, glyphs, motion
./build/leven-example-starter
```

Outside a Leven OS session the window has the frame of that desktop and blur may be missing.

## What is where

| Path | Contents |
|---|---|
| `tokens.json` | colours, spacing, corners, type, motion, sizes; the only place for these values |
| `tools/check-app.mjs` | finds hand-written colours, times and curves in an app |
| `tokens.mjs` | checks tokens (including contrast) and generates `Tokens.qml` and headers: `node tokens.mjs` |
| `components/` | shared QML elements |
| `src/` | C++ part: settings, fonts, colours, blur, keyboard focus, window memory |
| `examples/` | `starter` (template app) and `gallery` (every element in its states) |
| `docs/` | the rules above |
| `fonts/`, `icons/`, `wallpapers/`, `translations/` | assets and texts of the elements |

A change here shows in every app, so check several.

Part of [Leven OS](https://github.com/Leven-OS). GPL-3.0-or-later.
