# Todo

A [Noctalia](https://github.com/noctalia-dev/noctalia) plugin that shows today's, this
week's, and this month's TODOs from one markdown file. The bar shows how many top-level items in Today are still open.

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
- Keys work too. `j`/`k` or the arrows move the cursor. Space or Enter checks the item. `h`/`l`
  collapse and expand it. Tab and Shift+Tab switch tabs. Escape closes the panel.
- The pencil opens the file in your editor. The panel reloads whenever the file changes.
- Nothing moves between tabs by itself. Move items by editing the file.

The file is `~/todo.md` by default, and is created if missing. The gear in the panel opens the
settings, which choose the file and the editor. The editors are the system default, VS Code, Zed, and Neovim. Neovim
runs in Ghostty, kitty, Alacritty, foot, or WezTerm. The settings list only the installed
ones. To add an editor or terminal, add a line to the tables in `noctalia/v4/todo-md/launch.js`.

## Install

Only Noctalia Shell v4 is supported for now.

```sh
noctalia/v4/install.sh
```

Then restart Noctalia, enable Todo in Settings > Plugins, and add its widget to the bar.
Keep the folder, because Noctalia loads the plugin from it.

## Test

```sh
node --test noctalia/v4/test_*.js
```
