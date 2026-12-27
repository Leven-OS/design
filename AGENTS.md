# Guide for agents

This repository is the design system of Leven OS: rules, shared elements, tokens and assets.

Common rules of the project first: https://github.com/Leven-OS/docs (AGENTS.md). Record every task there.
To build and test this part with the rest, use https://github.com/Leven-OS/leven.

## Reading order

Building or changing a screen: `docs/01` → `02` → `03` → `04` → `07`, then `06` while coding and `10` before you finish.
Starting a new app: also `docs/08`, and copy `examples/starter`.
Changing a shared element or a token: also the gallery, and every app that uses it.

## Rules that are never broken

1. No colour, size, radius, duration or curve written by hand in an app. Use `Tokens`.
2. No own copy of an element (button, dialog, menu, field, scrollbar, message). Missing something: add it to `components/` here, as its own change. If you cannot, tell the owner; do not hide a copy in the app.
3. Motion only explains where something came from or went. One curve. With reduced motion nothing travels.
4. Everything works with mouse, keyboard and screen reader, in dark and light, at 150 % text, in the smallest window.
5. A reversible action runs at once and can be undone. Only what cannot be undone asks first.
6. Look, behaviour, scope and architecture are the owner's decisions. Propose; do not change an approved decision.
7. Done means run and seen: screenshots compared with the reference. Say what you could not check.

## Order of values

Stability, clarity, speed, beauty, configurability. When two clash, the earlier one wins.
