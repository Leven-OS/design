# 4. Interaction

## States every control has

Rest, hover, press, selected, keyboard focus, disabled, and where it can happen loading and error. An element without them is not finished.

| State | Look |
|---|---|
| hover / press | `hover` / `keystroke` wash, 80 ms |
| selected item | `chosenCount` |
| selected place or view | `is_active` (quiet: only lighter) |
| keyboard focus | 2 px `accent` ring, only while using the keyboard (`Controls.byKeyboard`) |
| disabled | 45 % opacity; say why, unless obvious |
| loading | only after 300 ms |
| error | `error` border or text, plus words saying what to do |

`PushButton` does all of this; build clickable things from it and from the elements on top of it.

## Keyboard

- Everything clickable is reachable with Tab and works with Enter and Space. Lists and menus use arrows.
- A list is one Tab stop: arrows move inside it, Enter opens, and after deleting the focus stays on the neighbour ([pattern](07-patterns.md#keyboard-in-a-list)).
- Escape closes the top thing only: menu, then dialog, then search, then selection.
- Standard shortcuts: Ctrl+N new, Ctrl+F search, Ctrl+Z and Ctrl+Shift+Z undo and redo, Delete, F2 rename, Ctrl+W close, Alt+P side pane, Alt+Left back. Use `StandardKey` where Qt has one.
- A shortcut must not fire while the person is typing (`enabled: !writes`).
- After closing a layer, focus returns where it was.

## Undo and questions

- A toggle that stays in view (a tick box, a switch) needs no message: clicking again undoes it. Show the message when the thing leaves the view or is destroyed.
- Reversible: do it at once, show `Message` with Undo ("Deleted: Shopping · Undo"), keep Ctrl+Z working after the message is gone.
- Irreversible only: `Dialog` with a question that names the thing, a button that says the action, and Cancel. The destructive button is red and not preselected.
- A click outside never discards typed work. The form stays and says why, or discarding can be undone.

![Undo after deleting](images/starter-undo.jpg)

## Menus

- Right click opens what can be done with that thing; right click on empty space, with the place.
- The first entry is the default action. Destructive entries are last, after a separator.
- Disabled entries stay visible (`is_off`), so the menu does not change shape.
- Show the shortcut beside the entry.
- A menu never covers its button by accident and never leaves the window (`PopupMenu` handles it).

## Where actions live

One place at a time: in the side pane when it is open, in a bar below the list when it is closed and something is selected, in the context menu always. Never two copies on screen, never a bar that appears under the pointer (a slow double click then hits it: it has its own row).

## Selection and drag

- Single click selects, double click opens, Ctrl adds, Shift ranges, a rubber band selects.
- Dragging is a shortcut, never the only way.
- While dragging, show where it lands. After a drag, do not let the release click something.
- Holding files over a tab for 700 ms opens it.

## Long work

Show it where the result will be: the new item is already in its place, muted and not clickable, with a bar behind it, a percentage and a cross to cancel. Closing the window with work running asks, and no half-written file stays.

## Empty, loading, error

- Empty: one line saying what belongs here and one button to start.
- Nothing found: say so; keep the search open.
- Error: in words, where it happened (`Notice` in the page, `Message` for an action), with the next step.
- Missing hardware or unsupported features are not shown at all.

## Window sizes

Design for three: large (maximised on 1920×1080), normal (about 1100×700) and small (1024×768 screen), plus 150 % text. When space runs out, in this order: narrow the margins, shorten labels to glyphs with tooltips, collapse the sidebar into a button, hide the side pane, turn details into bars or dots. Never a horizontal scrollbar, never two rows of tabs or toolbar.

![Calendar with 150 % text](images/ref-calendar-text-150.jpg)

## Accessibility

- Every control has a name (`hintLabel`, `Accessible.name`) and role.
- Colour never carries meaning alone.
- Touch targets 44 px where touch is expected.
- Messages use `Accessible.AlertMessage`; the shared elements already do.
- Reduced motion and high contrast come through `Tokens`.
- Bigger text is screen scaling: test at `SCALE_FACTOR=1.5` on the small screen.

## Window frame

Apps use the common frame drawn by the window decoration. An own top row (`ownHeader: true`, with `WindowControls` and `WindowHandle`) needs the owner's approval; today Files (tabs beside the window buttons) and Calendar have it. Such an app is listed in the `ownHeader` token.
