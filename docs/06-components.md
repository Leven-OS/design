# 6. Elements

`import Design`. Every element is in [`components/`](../components/); the gallery shows the common ones in their states. Properties not listed here are ordinary `Item` properties.

![Controls](images/gallery-controls.jpg)

## Window and page

| Element | Use | Main properties |
|---|---|---|
| `AppWindow` | the window of an app: translucent surfaces, blur, size memory, tooltips, dimming when inactive | `sidebar` (width of the left strip), `sidebarTop`, `ownHeader`, `defaults`, `tooltip(item)` |
| `ToolbarRow` | 48 px row for the view's actions, 8 px side margins built in | children |
| `StatusLine` | 32 px bottom strip: counts, free space | `text`, `toRight` |
| `Bar` | full-width section heading strip | `text` |
| `CardPage` | scrolling settings-like page with heading, subpages, search of rows | `headline`, `beside`, `cast`, `parts`, `find(label)`, `back()` |
| `SidebarEntry` | entry of the left strip | `text`, `character` / `icon` / `dot`, `chosen`, `glyphOnly`, `tapped()` |
| `WindowControls`, `WindowHandle` | window buttons and drag area, only with `ownHeader` | — |

## Buttons and switches

| Element | Use | Main properties and signals |
|---|---|---|
| `PushButton` | the base of everything clickable | `chosen`, `main`, `quiet`, `corner`, `backdrop`, `hintLabel`, `tooltip`; `tapped()`, `middle()`, `rightClick(x, y)`, `wheelTurn(o)` |
| `TextButton` | labelled button | `text`, `character`, `main`, `dangerous`, `least` |
| `IconButton` | glyph button, label required | `character`, `hintLabel`, `extent`, `chosen`, `tint` |
| `Switcher` | on / off, applies at once | `is_on`, `hintLabel`; `toggled(yes)` |
| `TickBox` | tick off, choose several | `checked`, `hintLabel`; `toggled(yes)` |
| `Switching` | 2 to 4 short views or modes | `options: [[value, label, glyph?]]`, `value`; `chosenCount(value)` |
| `Choice` | a card with a preview (theme, layout) | `text`, `chosen`, preview as children |
| `SliderBar`, `SliderRow` | value in a range | `least`, `most`, `step`, `defaults`, `value`; `change(value)` |
| `GrowingSearch` | magnifier that grows into a field over its neighbours | `text`, `hint`, `breadth`, `opened`, `progress` (fade covered neighbours by `1 - progress`), `open_up()`, `closeUp()` |

A button placed inside a `PushButton` works (children sit above its click area). Inside a clickable row give a `TickBox` or small button its own handler and let the row do the main action.

The signals only report; the owner of the value sets it: `Switcher { is_on: model.enabled; onToggled: v => model.setEnabled(v) }`.

## Text input

| Element | Use | Main properties |
|---|---|---|
| `Field` | one line | `text`, `hint`, `character`, `error`, `input`; `confirmed(text)`, `cancelled()`, `takeFocus()` |
| `PasswordField` | password with reveal | as `Field`, `revealed` |
| `InputField` | several lines | `text`, `hint` |
| `FieldRow` | name, explanation and field in a card | `label`, `description`, `error`, `fieldWidth` |
| `SignInField` | password on sign-in surfaces with verifying and success | `verifying`, `success`, `error`, `message`, `reject()` |

## Cards and rows

![Rows and cards](images/gallery-rows.jpg)

| Element | Use | Main properties |
|---|---|---|
| `Group` | card with a heading | `label`, `first`, `vacant`, `toRight` |
| `CardRow` | name, description, value, arrow | `character` / `icon`, `label`, `description`, `value`, `further`, `clickable`; `tapped()`; children sit on the right |
| `SwitcherRow` | row with a switch | `is_on`; `change(yes)` |
| `SelectionRow` | row that picks from a list | `entries: [{id, label, description?, icon?}]`, `picked`; `chosenCount(id)` |
| `DetailRow` | read-only fact, selectable | `label`, `value` |
| `Explanation` | heading with a paragraph | `headline`, `text` |
| `StatusCard` | the one most important state of a page | `character`, `headline`, `text`, `isGreen`, buttons as children |
| `StatusTile` | quick toggle | `character`, `label`, `status`, `is_on` |

## Questions, messages, menus

![Feedback](images/gallery-feedback.jpg)

| Element | Use | Main properties |
|---|---|---|
| `Message` | floating, after an action; fades after 7 s unless hovered; errors stay | `notify(text, actionTitle, work)`, `error(text)`, `closeUp()` |
| `Notice` | inside the page, about the page | `kind`: error, warning, success, info; `text`, `closable`; `closed()` |
| `Dialog` | a question; Escape cancels | `headline`, `text`, `buttonList: [{text, action, main?, destructive?}]`, `focusedIndex`, `reveal()` |
| `Form` | a small form over the window | `headline`, `confirmButton`, `cancelButton`, `canConfirm`, `dangerous`, `closeItself`; `confirmed()`, `open_up()` |
| `QuestionSheet` | base of the two above | |
| `SelectionList` | picking from many, searchable above 8 | `entries`, `chosenItem`; `chosenCount(id)`, `open_up()` |
| `PopupMenu` | context menu | `entries: [{text, action, hotkey?, separated?, isChecked?, is_off?}]`, `reveal(item, x, y, subject)`, `breadth` |
| `Options` | menu above a corner button with descriptions and toggles | `entries` |

## Drawing

| Element | Use | Main properties |
|---|---|---|
| `TextLabel` | all text | `styleName` |
| `Character` | glyph | `name`, `extent`, `tint`, `stroke` |
| `Icon` | theme picture | `sourceRef`, `extent` |
| `Area` | layer above windows that grows from its edge (menu, side panel) | `expanded`, `message` (from the right) |
| `Offset` | scrollbar | `place`, `total`, `window`; `to(place)` |
| `Indicator` | progress or disk usage | `ratio`, `tint` |
| `Dot` | colour of a calendar or category | `tint` (palette name) |
| `Cutout` | rounded picture | |
| `Month` | small month for picking a day | |

System pieces used by the shell: `Avatar`, `QrCode`, `KeyboardLayout`, `CapsLock`, `Microphone`, `Sound`, `SoundOutputs`, `RingingCard`, `AppPermissions`.

## Glyph names

For `Character { name }`, `IconButton { character }` and others:

`accessibility`, `addButton`, `advanced`, `again`, `area`, `arrow`, `back`, `battery`, `bell`, `bluetooth`, `blurring`, `bolt`, `cable`, `calendar`, `camera`, `charging`, `checkmark`, `clock`, `closeAction`, `copy`, `crop`, `design`, `disk`, `doPin`, `doc`, `down`, `downloads`, `driver`, `edit`, `eject`, `eraseAfter`, `eye`, `fitWidth`, `flashDrive`, `flipHorizontal`, `flipVertical`, `folder`, `following`, `followingSong`, `further`, `gauge`, `graph`, `grid`, `headphones`, `highlighter`, `history`, `home`, `info`, `internet`, `key`, `keyboard`, `leaf`, `list`, `lockscreen`, `logo`, `microphone`, `minus`, `month`, `mouse`, `music`, `newFolder`, `noBell`, `noEye`, `noMicrophone`, `output`, `paneRight`, `panel`, `paused`, `person`, `phone`, `picture`, `place`, `play`, `plus`, `previous`, `printer`, `quieterSound`, `rectangle`, `repeat`, `rotateLeft`, `rotateRight`, `screen`, `searchField`, `settings`, `share`, `shield`, `shrinkScreen`, `sidebar`, `signOut`, `sound`, `soundOff`, `speaker`, `stash`, `subtitles`, `sun`, `swap`, `textFont`, `toLeft`, `toRight`, `trash`, `turnOff`, `up`, `video`, `warnings`, `wholeScreen`, `wifi`, `wifiMedium`, `wifiOff`, `wifiWeak`, `windows`.

## Adding an element

Add it here when a second app needs it, or when it is a new kind of control. It must use only tokens, have all states, keyboard and screen reader support, translated strings (`translations/design_cs.ts`), and a place in `examples/gallery`. Its file name must not clash with a type in any app or the shell (the shared one would silently win or lose). Run `node tokens.mjs`; it fails on a hand-written colour.
