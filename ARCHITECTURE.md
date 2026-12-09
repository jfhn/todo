# Architecture

Each shell gets its own front-end under `<shell>/<version>/`. Today that is only
`noctalia/v4/`. The front-ends share nothing, so a new one, like `noctalia/v5/`, is a
new folder with its own plugin, installer, and tests.

## Noctalia v4

`noctalia/v4/todo-md/` is the plugin. `noctalia/v4/install.sh` symlinks it into
`~/.config/noctalia/plugins/`.

- `outline.js` is the file format, and the place to start reading. `parse` turns the
  text into three sections of nested items. `rows` flattens a section into the rows the
  panel draws, skipping collapsed children. `toggled` returns the text with one checkbox
  flipped. It uses no Qt, so `test_outline.js` runs it under node.
- `Main.qml` lives as long as the shell. A `FileView` watches the file, and `file` holds
  its text or the read error. It also holds the collapsed rows, because v4 destroys the
  panel on close. A check-off writes the toggled text and updates `file` at once. The
  pencil runs `Launch.command`, and shows a toast if the settings name an unknown id.
- `Panel.qml` draws the tabs and the rows of the chosen tab, and handles the keys. It only
  calls `Main`.
- `BarWidget.qml` shows `Main.openToday` and toggles the panel.
- `launch.js` holds the literal tables of editors and terminals. `command` turns the
  chosen ids into the argv that opens the file. `test_launch.js` runs it under node.
- `Settings.qml` edits the file path, the editor, and the terminal. It runs
  `command -v` once to offer only installed editors and terminals.

Data flows one way: file → `Main.file` → `Outline.parse` → `Outline.rows` → panel. A
check-off goes back through `Outline.toggled` → file.
