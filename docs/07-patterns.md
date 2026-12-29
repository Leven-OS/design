# 7. Patterns

Recipes for whole parts of an app. The complete runnable versions are in [`examples/starter`](../examples/starter/Main.qml) and in the [Files](https://github.com/Leven-OS/files) and [Calendar](https://github.com/Leven-OS/calendar) apps.

![Files](images/app-files.jpg)

## Window anatomy

```
┌──────────────────────────────────────────────┐
│ frame (decoration), or own header            │
├─────────┬────────────────────────┬───────────┤
│ sidebar │ toolbar                │ side pane │
│ places  ├────────────────────────┤ preview,  │
│         │ content                │ facts,    │
│         ├────────────────────────┤ actions   │
│         │ status / selection bar │           │
└─────────┴────────────────────────┴───────────┘
```

The sidebar is for places, the toolbar for the view, the pane for the selected thing. Leave out what the app does not need.

| Area | Size | Surface |
|---|---|---|
| sidebar | 208 | `sidebarSurface` (drawn by `AppWindow.sidebar`) |
| toolbar | 48 | window |
| content | rest | window |
| side pane | about 300 | `lowered` |
| status | 32 | `bar` |

## Pane that slides

The outer item animates its width and clips; the inner content keeps the full width.

```qml
Item {
    id: pane
    width: window.paneOpen ? 300 : 0; clip: true; visible: width > 0
    property bool prepared: false
    Component.onCompleted: Qt.callLater(() => prepared = true)
    Behavior on width { enabled: pane.prepared; Glide {} }
    Rectangle { width: 300; height: parent.height; color: Tokens.lowered }
}
```

## List that makes room

```qml
ListView {
    add: Transition { Glide { property: "x"; from: -Tokens.space7 } Glide { property: "opacity"; from: 0; to: 1 } }
    remove: Transition { Glide { property: "opacity"; to: 0 } }
    displaced: Transition { Glide { properties: "y" } }
    move: Transition { Glide { properties: "y" } }   // reordering
}
```

![A finished archive among files](images/ref-files-packing.jpg)

## Keyboard in a list

Tab order of separate row buttons follows creation, not the screen. Make the list the only Tab stop.

```qml
ListView {
    activeFocusOnTab: true
    Keys.onUpPressed: window.step(-1)      // moves the current index over shown rows
    Keys.onDownPressed: window.step(1)
    Keys.onReturnPressed: window.open()
    delegate: PushButton { activeFocusOnTab: false; chosen: window.current === index }
}
```

After deleting, select the neighbour if the list had focus. Complete code: the starter.

## One column, no places

A checklist, a timer or a form has no sidebar. Keep the content one centred column, at most `Tokens.sizeContentWidth`, so a maximised window does not stretch rows across the screen.

```qml
Item {
    id: column
    anchors { top: parent.top; bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
    width: Math.min(parent.width - 2 * Tokens.space5, Tokens.sizeContentWidth)
}
```

- The quick-add field sits on top, focused at start; Enter adds and keeps the focus.
- Sections are headings with space above (`Group { label }` or a `TextLabel`), not heavy strips.
- Repeated row actions are quiet (`IconButton`, or shown on hover and focus), so they do not compete with the content.
- A small window needs a smaller `minimumWidth`, not a different layout.

## View that travels (month, week, page)

Keep two sheets. On change, fill the hidden one, start it just outside, move both by the same distance, hide the old one. Shared content (the week two months have in common) stays one thing. Full code: `MonthView.qml` in the Calendar app.

## Switching views

Stack the views and cross-fade; unrelated views do not slide.

```qml
component View: Item { opacity: on ? 1 : 0; visible: opacity > 0; enabled: opacity === 1
    property bool on; Behavior on opacity { Glide {} } }
```

## Search in a full toolbar

`GrowingSearch` covers its neighbours. Fade them with `opacity: 1 - search.progress` and set `enabled: !search.opened`. Do not hide them: the row would jump.

## Day or item overview

A column on the right with the selected day: date large, then what is next with the time left, then the rest, then a quick-add field at the bottom. The most likely question ("what now?") gets the biggest answer.

![Week view, light](images/ref-calendar-week-light.jpg)

## Card of an item that turns into a form

Click opens a card (`Form` with `cancelButton: "Close"`, `confirmButton: "Edit"`): title, when, where, note, then Share and Delete. Edit replaces it with the form. Rare fields are under "More options". Repeating items ask "only this one or all?".

## Tabs beside the window buttons

Own header only with approval. The open tab joins the content below (the strip around it is `lowered`), tabs share the width between 64 and 220 px, the rest of the strip drags the window, middle click closes, drag reorders, files held over a tab open it. Code: `Tabs.qml` in the Files app.

## Sharing

One window "Send to whom" for the whole system: own devices first, then nearby, then e-mail, shelf and copy. Today the `platform` service offers paired devices; the app adds "Copy as text".

```qml
PopupMenu { entries: Sharing.targets.map(z => ({ text: qsTr("Send to %1").arg(z.name), action: () => Sharing.sendText(z.id, text) }))
    .concat([{ text: qsTr("Copy as text"), action: () => copy() }]) }
```

## Undo

The core of the app keeps a history of reversible steps; the view only shows `Message` and calls `undo()`. Keep history after the message disappears.

## Traps

Learned the hard way. Each one fails silently.

| Trap | What to do |
|---|---|
| A pointer handler written as an ordinary child of `PushButton` lands in its content and can swallow clicks | attach it with `data:` |
| A `Repeater` over a JavaScript array rebuilds on every change and a click is lost | give it a count and read the data by `index` |
| `HoverHandler` beside clickable items does not know about the pointer over them | put it on their ancestor |
| `ListView` overwrites the `x` of rows | indent an item inside a wrapper |
| `visible: opacity > 0` on a control revealed by the pointer loses a fast click | `visible: revealed \|\| opacity > 0` |
| Inside a component, `window: window` refers to itself | pass it through a differently named property |
| A colour role or property starting with `on` + capital is read as a signal handler | do not name it so |
| A `Window` created by a `Loader` that is not in a window stays hidden | create windows with `Instantiator` |
| A menu positioned before its entries are laid out sticks out of the window | bind the position to its height |
| A shadow under a translucent surface darkens it | cut the inside out (`Area`) |
| A bar that appears under the pointer catches the second click of a slow double click | give it its own row |
