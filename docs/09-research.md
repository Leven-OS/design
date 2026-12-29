# 9. Research

Why the system is the way it is. State of 27 December 2026.

## Other systems

Read at the source:

| Source | What was taken |
|---|---|
| Windows 11 [keyboard](https://support.microsoft.com/en-us/accessibility/windows/keyboard-shortcuts-in-windows), [typography](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/typography), [motion](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/motion) | tabs with Ctrl+T, Ctrl+W, Ctrl+Tab; preview pane with Alt+P; familiar habits for people coming from Windows |
| macOS [Calendar events](https://support.apple.com/guide/calendar/icalwr13-events/mac), [Finder views](https://support.apple.com/guide/mac-help/mchldaafb302/mac) | an event opens as a card before editing; preview and actions beside the list |
| GNOME [typography](https://developer.gnome.org/hig/guidelines/typography.html), [month design](https://gitlab.gnome.org/Teams/Design/whiteboards/-/issues/202) | hierarchy by weight and tone |
| ChromeOS [Files](https://support.google.com/chromebook/answer/1700055) | a small set of actions, plain words |
| Nielsen Norman Group on [animation duration](https://www.nngroup.com/articles/animation-duration/) and [visual hierarchy](https://www.nngroup.com/articles/visual-hierarchy-ux-definition/) | short motion; few levels of importance |

Seen only in search results, **not verified on the page**: sharing in [Windows](https://support.microsoft.com/windows/share-things-with-nearby-devices-in-windows-0efbfe40-e3e2-581b-13f4-1a0e9936c2d9) and [macOS](https://support.apple.com/guide/mac-help/mh40614/mac), the endless month of GNOME, Material 3 curves, Notion Calendar.

## Motion, measured

The old curves and times were judged by the owner as "often without sense and without a curve". Measured:

| Curve | 80 % of the travel | Feels |
|---|---|---|
| old entrance (0.2, 0.8, 0.2, 1), 200 ms | 55 ms, about 3 frames | a jump |
| `moveCurve` (0.3, 0, 0.1, 1), 260 ms | 120 ms | start and landing both visible |

With `moveCurve`, 95 % is done at 180 ms of 260 and at 249 ms of 360.

## Contrast, measured

Primary text 16.5 against secondary 12.3 was a difference the eye hardly saw. The secondary level went to about 9 on an opaque surface and a third level (`text3`, about 5) was added for facts that are only looked up.

## Lessons from review of the Files and Calendar design

A reviewer who did not build it found, among others: a slow double click sending a file to the trash because a bar appeared under the pointer; an event written in February saved to December; a click outside discarding typed edits; undo lasting only six seconds; unclear place to add an event; flying events showing a wrong time on the way. Each became a rule in [Interaction](04-interaction.md) or [Motion](03-motion.md).

## Decisions of the owner

Do not change these without asking; do not make the owner repeat them.

| Date (2026) | Decision |
|---|---|
| 23.12 | ordinary people, not enthusiasts; matte surfaces, professional, not childish; no "liquid glass" |
| 23.12 | one shared library; a change of an element changes everything |
| 23.12 | flat elements: no gradients, frames, shadows on controls, or line under fields |
| 23.12 | one corner radius |
| 23.12 | own apps use the common window frame |
| 24.12 | dark default with a light wallpaper, Sora, silk-fold wallpapers |
| 24.12 | windows nearly neutral; system colour only on what is on, selected or primary |
| 24.12 | layers above windows lighter with a brighter edge; surroundings not dimmed |
| 25.12 | simple system that advises and explains but does not forbid |
| 27.12 | Files: tabs in one row with the window buttons. Calendar: own top row |
| 27.12 | one curve and 160 / 260 / 360 ms for the whole system, later adjustable in Settings |
| 27.12 | quietest text about 5:1 (at least 4.5); wallpaper behind the date; single-colour place icons (open to revision) |

## Rejected looks

Glass everywhere, gradients and childish matte blocks; a split, large Windows copy; a dull, empty menu with a thin panel; a panel whose shape grows; tool windows of different styles beside each other.

## Not verified

Smoothness on real graphics hardware and at 165 Hz, touch, a screen reader session, custom light wallpapers, and tests with real people.

## Credits

Font Sora and the other fonts: OFL, see `fonts/`. App and folder pictures on the screenshots: [WhiteSur](https://github.com/vinceliuice/WhiteSur-icon-theme), GPL-3. Photographs in the `ref-files-*` pictures: Unsplash via picsum.photos; they are only illustrations in a mock and not part of the system.
