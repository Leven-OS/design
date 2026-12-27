# 5. Words

Words are part of the design. Code is in English; every visible string goes through `qsTr` and is translated (Czech uses the polite form).

- **Name by what the person sees,** not by how it works: "Safely remove", not "Unmount".
- **Verbs on buttons:** "Save changes", "Empty trash". Never "OK", "Yes", "Submit".
- **The same word through the whole flow:** the button "Delete" produces the message "Deleted: …".
- **Short sentences, sentence case.** No "Oops", no exclamation marks, no abbreviations a box does not print (Wi-Fi, USB, Bluetooth are fine).
- **Errors:** what happened, then what to do. No codes.
- **Placeholders** name the field or give one example, shown when it helps.
- Counts use plurals: `qsTr("%n item(s)", "", count)`.
- Titles of the thing in quotes: `qsTr("Permanently delete “%1”?").arg(name)`.
- Dates and times come from `Qt.locale()`, never from a hand-made format of month names.

| No | Yes |
|---|---|
| Connection error (code 7) | The Wi-Fi password doesn't match. Try typing it again. |
| Operation failed | The file could not be copied, there is no space on the disk. |
| Are you sure? | Empty the trash? Everything in it will be deleted. This can't be undone. |
| Restart session | Sign out |
