# Todo

A Noctalia v4 plugin that shows today's, this week's, and this month's TODOs from one
markdown file. The bar shows how many top-level items in Today are still open.

```markdown
# Today
- [ ] Call landlord
- [ ] Thesis chapter 2
  - [x] Outline
  - [ ] Related work

# Week
- [ ] Renew passport

# Month
- [ ] Tax return
```

- Each heading is one tab. Any other heading ends the tab above it.
- Bullets nest by indentation. An item with children has a chevron that collapses it.
- Clicking an item checks or unchecks it in the file. A bullet without `[ ]` counts as open.
- The pencil opens the file in your editor. The panel reloads whenever the file changes.
- Nothing moves between tabs by itself. Move items by editing the file.

The file is `~/todo.md` by default, and is created if missing. The gear in the panel opens the
settings, which choose the file and the editor. The editors are the system default, VS Code, Zed, and Neovim. Neovim
runs in Ghostty, kitty, Alacritty, foot, or WezTerm. The settings list only the installed
ones. To add an editor or terminal, add a line to the tables in `todo-md/launch.js`.

## Install

```sh
./install.sh
```

Then restart Noctalia, enable Todo in Settings > Plugins, and add its widget to the bar.

## Test

```sh
node --test test_*.js
```
