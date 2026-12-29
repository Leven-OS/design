# 1. Principles

Leven OS is for ordinary people who want their computer to work. The design is calm, dense enough to be useful and quiet enough to be read. It should look made by one hand.

## The eight principles

1. **One thing leads.** Each view has one main content and at most one primary button. Everything else is quieter. If two things shout, one is wrong.
2. **Show what is needed, keep the rest one click away.** Default state: the task. Rare options live under "More options", in a menu or in the side pane. Test: more than seven common choices on one screen means something moves a level down.
3. **KISS.** The obvious way, with the fewest parts. A feature that needs an explanation is redesigned first.
4. **Space, not lines.** Groups are made with spacing and tone. Borders appear only on windows, floating layers, errors and in high contrast.
5. **Colour means state.** Green (the system hue) says selected, on, or the main action. Places and views are only lighter. Meaning colours (error, warning, close) never change with the hue.
6. **Motion explains.** See [Motion](03-motion.md). Nothing moves by itself, nothing bounces, nothing makes a person wait.
7. **Forgive.** Undo instead of confirmation. Nothing is lost by closing, clicking elsewhere or losing power.
8. **Say it in words.** "Delete permanently", not "OK". Errors say what happened and what to do.

## What wins

| Clash | Winner |
|---|---|
| a nice effect against a stutter | no effect |
| a shorter label against a clear one | the clear one |
| one more setting against a good default | the default |
| a familiar Windows habit against a clever new way | the habit, unless the new way is obviously better |
| consistency against a local improvement | consistency; improve the shared element instead |

## Before designing

- Say who the person is and what they came to do, in one sentence.
- Look at how Windows 11, macOS, GNOME and ChromeOS solve it. Take the reason, not the shape. Mark what you could not verify.
- List the states: empty, one item, hundreds, very long names, error, offline, loading, read only.
- Check the result against earlier decisions (table in [Research](09-research.md)) so nobody has to repeat a wish.

## Criticise your own work

Before showing anything, argue against it: what would a tired person misread, what breaks with 500 items, what does a slow double click hit, what happens after a mistake. State the trade-offs you keep and why. A second reviewer who did not build it finds more.
