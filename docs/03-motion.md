# 3. Motion

Motion answers one question: where did this come from, or where did it go? If it answers nothing, there is no motion.

## One curve, three times

| Token | Value | Use |
|---|---|---|
| `Tokens.moveCurve` | cubic-bezier(0.3, 0, 0.1, 1) | everything that moves or appears |
| `Tokens.exitCurve` | cubic-bezier(0.4, 0, 1, 1) | something leaving for good (closing a layer) |
| `Tokens.durationInstant` | 80 ms | hover, press, colour of a field |
| `Tokens.durationSmall` | 160 ms | switch, small shift, closing anything |
| `Tokens.durationMedium` | 260 ms | pane, highlight, list reorder, view cross-fade, growing search |
| `Tokens.durationLarge` | 360 ms | a whole view travels (month to month), large preview, opening a layer |

Frequent things take 160 ms or less. Nothing exceeds 360 ms (checked by `tokens.mjs`). Closing is shorter than opening. No springs, no overshoot, no bounce.

With this curve 80 % of the travel of a 260 ms move is done after 120 ms, and both the start and the landing are visible. The earlier entrance curve (0.2, 0.8, 0.2, 1) finished 80 % in 55 ms of 200 and read as a jump; it was removed.

## The one snippet

```qml
component Glide: NumberAnimation {
    duration: Tokens.reduceMotion ? 0 : Tokens.durationMedium
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Tokens.moveCurve
}
Behavior on x { Glide {} }
```

Never write milliseconds, a curve or `Easing.OutCubic` in an app. A `NumberAnimation` without `easing` is linear: always set the curve.

## What moves and what does not

| Moves | How |
|---|---|
| month or week changes | the sheets travel as one, up and down for months, sideways for weeks; the shared week stays one week; arrows point where it travels |
| subfolder, back | arrives from the right, returns from the left, short shift, `durationSmall` |
| a highlight changes place (segmented switch, selected day) | it slides there |
| pane or sidebar opens | its width grows; its content keeps its final width so text does not reflow |
| menu, panel, quick settings | grows out from its button, nothing scales, text stays sharp (`Area`) |
| item added | arrives from the left while others make room |
| item removed | fades, others close the gap |
| search opens | the field grows out of the magnifier over its neighbours, nothing else shifts (`GrowingSearch`) |
| large preview | grows from the item |
| work in progress | a bar behind the row, in place; on completion a light crosses it once and a tick appears |

| Does not move | Why |
|---|---|
| switching tabs, selecting a file, content of a pane, changing the shown day | frequent; motion would only delay |
| unrelated places | there is no path between them |
| hover | colour fade only, never scale or lift |
| page or window load | no staggered entrances |

Rejected after trying: a folder name flying into the heading, a new event flying out of its field, thumbnails growing under the pointer, text sliding on each selection, disabling and hiding neighbours at once when search opens (the bar jumped).

## Rules

- **Never make a person wait.** Controls work during an animation; typing into a search works at once; an animation can be interrupted and restarted.
- **Do not animate first appearance.** Enable a `Behavior` only after the first layout:
  ```qml
  property bool prepared: false
  Component.onCompleted: Qt.callLater(() => prepared = true)
  Behavior on width { enabled: prepared; Glide {} }
  ```
- **Show completion only where progress was.** Elsewhere the finished item just arrives.
- **Delay spinners** 120 to 300 ms so quick work does not flash.
- **Reduced motion** (`Tokens.reduceMotion`): no travel. Set `duration: 0` for movement; token times already drop to at most 80 ms for fades. Skip decorative sequences entirely.
- **Two layers, one moment.** When one thing leaves and another arrives, run them together (`ParallelAnimation`), not one after another.
- **One wheel step, one move.** Ignore further wheel events while a view travels.

## Completion light

```qml
SequentialAnimation {
    ParallelAnimation {
        NumberAnimation { target: light; property: "x"; from: -light.width; to: row.width; duration: 620; easing.type: Easing.BezierSpline; easing.bezierCurve: Tokens.moveCurve }
        SequentialAnimation { PauseAnimation { duration: 400 } NumberAnimation { target: fill; property: "opacity"; to: 0; duration: 500 } }
    }
}
```

This one-off celebration (the Files app, `qml/Finish.qml`) is the only sequence allowed beyond 360 ms: it blocks nothing and happens once per finished job.

## Judging it

Watch it five times slower, then at normal speed. Ask: can I say what moved where? Did anything jump at the start or end? Did something unrelated shift? Would I be annoyed the hundredth time? Test with the software renderer too: a stutter means a cheaper effect, not a longer one.
