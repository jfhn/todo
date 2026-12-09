// Run with: node --test noctalia/v4/test_launch.js
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const source = fs.readFileSync(path.join(__dirname, "todo-md", "launch.js"), "utf8").replace(".pragma library", "");
const launch = vm.runInNewContext(source + "\n({ command })");

test("command builds the argv for each editor and terminal", () => {
  for (const [editor, terminal, expected] of [
    ["system", "", { ok: true, argv: ["xdg-open", "/t.md"] }],
    ["code", "ghostty", { ok: true, argv: ["code", "/t.md"] }],
    ["zed", "", { ok: true, argv: ["zed", "/t.md"] }],
    ["nvim", "ghostty", { ok: true, argv: ["ghostty", "-e", "nvim", "/t.md"] }],
    ["nvim", "kitty", { ok: true, argv: ["kitty", "nvim", "/t.md"] }],
    ["nvim", "wezterm", { ok: true, argv: ["wezterm", "start", "--", "nvim", "/t.md"] }],
    ["emacs", "ghostty", { ok: false, error: 'Unknown editor "emacs".' }],
    ["nvim", "", { ok: false, error: 'Unknown terminal "" for Neovim (terminal).' }],
  ])
    assert.deepEqual(JSON.parse(JSON.stringify(launch.command(editor, terminal, "/t.md"))), expected, editor + " in " + terminal);
});
