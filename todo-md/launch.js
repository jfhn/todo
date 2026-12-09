.pragma library
// How to open the TODO file in the editor the settings name. It uses no Qt, so node can test it.
//
// A GUI editor runs as `argv path`. A TUI editor runs inside a terminal, as
// `terminal.argv editor.argv path`.

const editors = [
  { "id": "system", "name": "System default", "kind": "gui", "argv": ["xdg-open"] },
  { "id": "code", "name": "VS Code", "kind": "gui", "argv": ["code"] },
  { "id": "zed", "name": "Zed", "kind": "gui", "argv": ["zed"] },
  { "id": "nvim", "name": "Neovim (terminal)", "kind": "tui", "argv": ["nvim"] }
];

const terminals = [
  { "id": "ghostty", "name": "Ghostty", "argv": ["ghostty", "-e"] },
  { "id": "kitty", "name": "kitty", "argv": ["kitty"] },
  { "id": "alacritty", "name": "Alacritty", "argv": ["alacritty", "-e"] },
  { "id": "foot", "name": "foot", "argv": ["foot"] },
  { "id": "wezterm", "name": "WezTerm", "argv": ["wezterm", "start", "--"] }
];

// { ok: true, argv } | { ok: false, error }. The ids come from settings.json, which the user
// may edit by hand, so an unknown id is a user error.
function command(editorId, terminalId, path) {
  const editor = editors.find(e => e.id === editorId);
  if (editor === undefined)
    return { "ok": false, "error": "Unknown editor \"" + editorId + "\"." };
  if (editor.kind === "gui")
    return { "ok": true, "argv": editor.argv.concat([path]) };
  const terminal = terminals.find(t => t.id === terminalId);
  if (terminal === undefined)
    return { "ok": false, "error": "Unknown terminal \"" + terminalId + "\" for " + editor.name + "." };
  return { "ok": true, "argv": terminal.argv.concat(editor.argv, [path]) };
}
