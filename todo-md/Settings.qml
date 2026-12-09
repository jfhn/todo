import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.Commons
import qs.Widgets
import "launch.js" as Launch

ColumnLayout {
  id: root

  property var pluginApi: null
  property real preferredWidth: 480 * Style.uiScaleRatio

  property string editor: pluginApi.pluginSettings.editor
  property string terminal: pluginApi.pluginSettings.terminal
  // The editor and terminal binaries found on PATH. null until the check below answers, and
  // until then every choice shows.
  property var installed: null

  readonly property var editorChoices: Launch.editors.filter(e => installed === null || installed.includes(e.argv[0])).map(e => ({ "key": e.id, "name": e.name }))
  readonly property var terminalChoices: Launch.terminals.filter(t => installed === null || installed.includes(t.argv[0])).map(t => ({ "key": t.id, "name": t.name }))
  readonly property bool needsTerminal: Launch.editors.find(e => e.id === editor)?.kind === "tui"
  // A saved terminal that is missing here gives way to the first one installed.
  readonly property string chosenTerminal: terminalChoices.some(c => c.key === terminal) ? terminal : terminalChoices[0]?.key ?? ""

  spacing: Style.marginM

  function saveSettings() {
    pluginApi.pluginSettings.filePath = pathInput.text.trim();
    pluginApi.pluginSettings.editor = editor;
    pluginApi.pluginSettings.terminal = chosenTerminal;
    pluginApi.saveSettings();
  }

  NTextInput {
    id: pathInput
    Layout.fillWidth: true
    label: "TODO file"
    description: "A markdown file with # Today, # Week, and # Month headings. It is created if missing."
    text: root.pluginApi.pluginSettings.filePath
    defaultValue: root.pluginApi.manifest.metadata.defaultSettings.filePath
  }

  NComboBox {
    Layout.fillWidth: true
    minimumWidth: 220 * Style.uiScaleRatio
    label: "Editor"
    description: "The pencil in the panel opens the file with it."
    model: root.editorChoices
    currentKey: root.editor
    onSelected: key => root.editor = key
  }

  NComboBox {
    Layout.fillWidth: true
    minimumWidth: 220 * Style.uiScaleRatio
    visible: root.needsTerminal
    label: "Terminal"
    description: root.terminalChoices.length > 0 ? "The terminal the editor runs in." : "No supported terminal is installed."
    model: root.terminalChoices
    currentKey: root.chosenTerminal
    onSelected: key => root.terminal = key
  }

  Process {
    running: true
    command: ["sh", "-c", "for b; do command -v \"$b\" >/dev/null && echo \"$b\"; done", "sh"].concat(Launch.editors.concat(Launch.terminals).map(entry => entry.argv[0]))
    stdout: StdioCollector {
      onStreamFinished: root.installed = text.split("\n").filter(line => line !== "")
    }
  }
}
