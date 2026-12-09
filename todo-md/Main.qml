import QtQuick
import Quickshell
import Quickshell.Io
import qs.Services.UI
import "launch.js" as Launch
import "outline.js" as Outline

// Lives as long as the shell. The panel is destroyed on close, so the file and the collapsed
// rows are kept here.
Item {
  id: root

  required property var pluginApi

  readonly property string path: {
    const setting = pluginApi.pluginSettings.filePath;
    return setting.startsWith("~/") ? Quickshell.env("HOME") + setting.slice(1) : setting;
  }
  // { kind: "loading" } | { kind: "ready", text } | { kind: "failed", error }
  property var file: ({ "kind": "loading" })
  readonly property var sections: file.kind === "ready" ? Outline.parse(file.text) : []
  readonly property int openToday: sections.length === 0 ? 0 : sections[0].items.filter(item => !item.done).length
  // The keys of collapsed rows, as Outline.rows builds them. Rows start expanded.
  property var collapsed: ({})

  function toggle(line) {
    if (file.kind !== "ready")
      throw new Error("Cannot toggle line " + (line + 1) + " while the TODO file is " + file.kind + ".");
    const text = Outline.toggled(file.text, line);
    view.setText(text);
    file = { "kind": "ready", "text": text };
  }

  function toggleCollapsed(key) {
    const next = Object.assign({}, collapsed);
    if (next[key])
      delete next[key];
    else
      next[key] = true;
    collapsed = next;
  }

  function openInEditor() {
    const settings = pluginApi.pluginSettings;
    const launch = Launch.command(settings.editor, settings.terminal, path);
    if (launch.ok)
      Quickshell.execDetached(launch.argv);
    else
      ToastService.showError("Cannot open the TODO file", launch.error);
  }

  FileView {
    id: view
    path: root.path
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.file = { "kind": "ready", "text": text() }
    onLoadFailed: error => {
      if (error !== FileViewError.FileNotFound) {
        root.file = { "kind": "failed", "error": FileViewError.toString(error) };
        return;
      }
      setText(Outline.template);
      root.file = { "kind": "ready", "text": Outline.template };
    }
  }
}
