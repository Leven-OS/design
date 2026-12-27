# 10. Review before "done"

Go through it honestly and report what fails or was not checked.

## Look

- [ ] Only shared elements and `Tokens`: `node tools/check-app.mjs <app folder>` in the design repository finds nothing. After changing tokens also `node tokens.mjs`.
- [ ] One primary button per view. Colour only for state.
- [ ] Three text levels are visibly different. Nothing under 13 px.
- [ ] Spacing from the scale; edges align; nothing touches a window edge by accident.
- [ ] Long names, 0, 1 and 500 items look right.

## Screenshots

- [ ] Dark and light.
- [ ] 1920×1080 maximised, about 1100×700, 1024×768.
- [ ] 150 % scaling (`HZ=60 SCALE_FACTOR=1.5` before the screenshot command) on the small screen. High contrast (`apply contrast true`).
- [ ] Compared side by side with the references in `docs/images/ref-*` or the approved design.

## Behaviour

- [ ] Every state: hover, press, selected, focus, disabled, loading, error, empty.
- [ ] Mouse only, then keyboard only, can finish the three main tasks.
- [ ] Slow and fast double click, right click everywhere, Escape at every layer.
- [ ] Undo for every reversible action; a question for every irreversible one.
- [ ] Closing with unsaved or running work loses nothing.
- [ ] Every string translated; names for the screen reader.

## Motion

- [ ] For each animation: what moved from where to where?
- [ ] One curve, token times, nothing on first appearance, nothing under reduced motion.
- [ ] Watched slowed down: no jump, no unrelated shift.

## Then

Ask someone who did not build it to break it. Report: what was done, what failed, what was not verified.

## How to take screenshots in the test Linux

With the whole project from [leven](https://github.com/Leven-OS/leven): write a scenario and run it on a headless desktop.

```bash
# tools/test-linux/scenario-myapp.sh
launch leven-myapp; sleep 3; screenshot window
read -r NX NY _ < <(window); n click 500 120; screenshot selected
apply dark false; screenshot light
```

```bash
tools/test-linux/shell.sh tools/test-linux/scenario-myapp.sh shots 1024 768
```
