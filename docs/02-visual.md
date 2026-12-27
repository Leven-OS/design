# 2. Visual language

All values live in [`tokens.json`](../tokens.json) and reach QML as `Tokens.*`. Numbers below are for reading; code never repeats them.

![Type and colour roles](images/gallery-type.jpg)

## Colour

One deep hue in many tones, dark translucent surfaces with the blurred wallpaper behind them. No gradients, gloss or bevels on controls.
Two themes share the same roles. Six hues (mint default, blue, purple, raspberry, apricot, stone) and eighteen wallpaper-derived sets are computed from the default by rotating the hue at constant brightness, so legibility never changes.

Colours are `#rrggbbaa` here; values are the default mint.

### Surfaces

| Role | Dark | Light | Use |
|---|---|---|---|
| `topSurface` | `#161a19f5` | `#fafbfbf7` | window content |
| `sidebarSurface` | `#1f2523f5` | `#eef2f0f7` | sidebar of the active window |
| `sidebar` | `#1f2523` | `#eef2f0` | sidebar of an inactive window |
| `overlay` | `#1c2422eb` | `#fdfefdf5` | menus, side panel, notifications |
| `raised` | `#262d2b` | `#ffffff` | dropdown menu, dialog, message, notice |
| `card` | `#ffffff12` | `#ffffffb3` | card, group of rows |
| `button` | `#ffffff1a` | `#0f1f1a14` | resting button |
| `lowered` | `#00000059` | `#0f1f1a12` | field at rest, side pane, tab bar, track of a segmented switch |
| `activeField` | `#ffffff24` | `#ffffffe6` | field while typing |
| `bar` | `#00000040` | `#0f1f1a0d` | heading and status strips |
| `backdrop` | `#161a19` | `#fafbfb` | opaque fallback without blur |
| `panel` | `#14211dd1` | `#f1f6f3e0` | the bottom panel |

### State

| Role | Dark | Light | Use |
|---|---|---|---|
| `is_active` | `#ffffff1f` | `#0f1f1a1c` | selected place or view (quiet), hover-like highlight |
| `chosenCount` | `#19764a` | `#a9dcc1` | selected item or row |
| `fill` | `#19764a` | `#0f7a4d` | primary button, text selection |
| `is_on` | `#23a566` | `#128a57` | switch that is on |
| `accent` | `#9cf5c4` | `#075a38` | keyboard focus ring, slider fill, progress |
| `hover` | `#ffffff12` | `#0f1f1a0f` | over anything clickable |
| `keystroke` | `#ffffff1f` | `#0f1f1a1c` | pressed |
| `greenHover` | `#00130f24` | `#0a3d2e14` | hover over a green surface |
| `closeAction` | `#c93f33` | `#c93f33` | close button on hover, destructive button |

### Text and lines

| Role | Dark | Light | Use |
|---|---|---|---|
| `text` | `#f6f8f7` | `#141a18` | everything ordinary |
| `text2` | `#d2dad7` | `#414a47` | secondary: descriptions, placeholders |
| `text3` | `#8f9b96` | `#646f6b` | looked up only: column headers, weekday names |
| `fillText` | `#ffffff` | `#ffffff` | text on fill and closeAction |
| `line` | `#ffffff17` | `#0f1f1a14` | the few dividers: inside menus |
| `margin` | `#ffffff3d` | `#0f1f1a33` | 1 px edge of floating layers |
| `fieldMargin` | `#ffffffa6` | `#0f1f1aa6` | marks that must reach 3:1 |
| `error` | `#ffe0dc` | `#8e2018` | error text and field border |
| `warning` | `#ffe3a3` | `#5e3d00` | warning |
| `success` | `#9cf5c4` | `#075a38` | success |

Rules:
- Surfaces, strips and cards are nearly neutral. Saturated colour appears only on what is on, selected, primary or marked.
- A status card colours only its symbol. A colour never carries meaning alone: add a word or a glyph.
- A calendar, tag or category takes a palette name (`Dot { tint: "apricot" }`), never a hex value.

## Contrast

Measured, not guessed: `node tokens.mjs` computes the worst case (pure white and pure black wallpaper under a translucent surface, with hover and selection) and fails below the limit.

| What | Minimum | Today, dark / light |
|---|---|---|
| text over the wallpaper | 4.5 | 7.3 / 8.8 |
| text in a window | 7 | 10.6 / 13.5 |
| secondary text | 4.5 | 5.4 / 4.5 |
| quietest text, only on opaque surfaces | 4.5 | 4.8 / 4.6 |
| field edge | 3 | 3.9 / 4.1 |

The three text levels must be visibly different: if two look the same, hierarchy is gone. High contrast (`Tokens.contrast`) makes surfaces opaque and adds 1 px frames (`Tokens.frame`).

## Type

Sora by default, Noto Sans as fallback; six other fonts can be chosen in Settings. Use `TextLabel` and its `styleName`:

| styleName | px / line | weight | Use |
|---|---|---|---|
| `male` | 13/17 | 400 | dates, sizes, descriptions. Smallest text allowed |
| `quiet` | 13/17 | 400, `text3` | column headers, weekday names |
| `text` | 14/19 | 400 | everything ordinary |
| `emphasis` | 14/19 | 500 | row names, button labels, selected item |
| `headline` | 18/24 | 500 | a question, status in a card |
| `big` | 28/36 | 400 | page heading |
| `docTitle` | 38/46 | 400 | the one thing a whole page is about |

`Tokens.fontDisplay` (64, weight 200) and `Tokens.fontClock` are for clocks and the big date.

- Weights are 200, 400 and 500. Nothing bolder.
- No all caps. Sentence case everywhere.
- A person who needs bigger text scales the screen ("size of text and controls", 100 to 200 %). Sizes in the app stay the same, but the window becomes that much smaller in logical pixels, so every layout must survive a small window.
- Rows still grow with their text (`Math.max(Tokens.sizeCardRow, texts.height + 20)`): other fonts and wrapping are taller, nothing clips.
- Digits in clocks, lists and counters have equal width: `font.features: ({ "tnum": 1 })`.
- Long names elide at the end (`elide: Text.ElideRight`); explanations wrap, at most 560 px wide.

## Spacing and size

- Spacing scale: 4, 8, 12, 16, 24, 32, 48 (`Tokens.space1` to `space7`). Nothing else.
- Inside an element 8 to 12, between related items 4 to 8, between groups 16 to 24.
- Controls are 36 px high (`sizeControl`), a list row 42, a card row at least 60, a toolbar 48, a status bar 32, a sidebar 208 wide.
- Click target at least 32×32, 44 for touch.

## Corners

One radius, 8 px (`Tokens.radiusM`), changeable by the person from 0 to 16: windows, cards, buttons, fields, switches. No corner is rounded where a side touches the screen edge, the panel or another window; full-width strips and sidebar entries have `corner: 0`. Parts under 12 px (dots, bars) may be smaller.

## Depth

| Level | What | Shadow |
|---|---|---|
| 0 | desktop | none |
| 1 | inactive window, card | `stin1` |
| 2 | panel, menu, notification | `stin2` |
| 3 | active window, dialog, dragged thing | `stin3` |

Inside a window nothing casts a shadow. A shadow under a translucent surface must be cut out underneath or it darkens it (see `Area`). Floating layers are one tone lighter with a 1 px `margin` edge; the surroundings of an open menu are not dimmed. A dialog dims its window.

## Icons

| Kind | Element | Rule |
|---|---|---|
| glyph (command, state) | `Character { name: "trash" }` | one colour, 24 grid, 1.6 px stroke or filled shape; 16 to 24 px |
| picture (file, app, folder) | `Icon { sourceRef: "folder" }` | theme icons, default WhiteSur; other apps keep their own icon |

![All glyphs](images/gallery-glyphs.jpg)

Places in a sidebar use glyphs, files and apps use pictures. An icon without a label has a `hintLabel` (tooltip and screen reader name). A new glyph goes into `components/Character.qml`, drawn on the 24 grid with round caps.

## Light theme

![Light theme](images/gallery-controls-light.jpg)

Light is not an inversion: it uses the same roles. Never test only dark.
