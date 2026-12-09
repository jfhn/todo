// Run with: node --test noctalia/v4/test_outline.js
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");

const source = fs.readFileSync(path.join(__dirname, "todo-md", "outline.js"), "utf8").replace(".pragma library", "");
const outline = vm.runInNewContext(source + "\n({ parse, rows, toggled, template })");

const file = `Notes before any heading are ignored.
- [ ] not in a tab

# Today
- [ ] Call landlord
- [ ] Thesis
  - [x] Outline
  - [ ] Related work
    * read Smith 2024
- Plain bullet

Some prose between bullets.
- [X] Upper-case X

## Week
\t- [ ] tab-indented, still top level
- [ ] Renew passport

# Notes
- [ ] not in a tab either

# month
+ [ ] Tax return
`;

const plain = value => JSON.parse(JSON.stringify(value));

test("parse builds the three tabs from their headings", () => {
  const [today, week, month] = outline.parse(file);
  assert.deepEqual(plain(today.items.map(i => [i.text, i.done, i.line])), [
    ["Call landlord", false, 4],
    ["Thesis", false, 5],
    ["Plain bullet", false, 9],
    ["Upper-case X", true, 12],
  ]);
  const thesis = today.items[1];
  assert.deepEqual(plain(thesis.children.map(i => [i.text, i.done])), [["Outline", true], ["Related work", false]]);
  assert.equal(thesis.children[1].children[0].text, "read Smith 2024");
  assert.deepEqual(plain(week.items.map(i => i.text)), ["tab-indented, still top level", "Renew passport"]);
  assert.deepEqual(plain(month.items.map(i => i.text)), ["Tax return"]);
});

test("parse of the template and of an empty file gives three empty tabs", () => {
  for (const text of [outline.template, ""])
    assert.deepEqual(plain(outline.parse(text)), [
      { title: "Today", items: [] },
      { title: "Week", items: [] },
      { title: "Month", items: [] },
    ]);
});

test("rows flatten depth-first and hide the children of collapsed items", () => {
  const today = outline.parse(file)[0];
  const open = outline.rows(today.items, {}, "Today", 0);
  assert.deepEqual(plain(open.map(r => [r.key, r.depth, r.hasChildren])), [
    ["Today/Call landlord", 0, false],
    ["Today/Thesis", 0, true],
    ["Today/Thesis/Outline", 1, false],
    ["Today/Thesis/Related work", 1, true],
    ["Today/Thesis/Related work/read Smith 2024", 2, false],
    ["Today/Plain bullet", 0, false],
    ["Today/Upper-case X", 0, false],
  ]);
  const closed = outline.rows(today.items, { "Today/Thesis": true }, "Today", 0);
  assert.deepEqual(plain(closed.map(r => [r.key, r.collapsed])), [
    ["Today/Call landlord", false],
    ["Today/Thesis", true],
    ["Today/Plain bullet", false],
    ["Today/Upper-case X", false],
  ]);
});

test("toggled flips one checkbox and keeps the rest of the file", () => {
  const lines = file.split("\n");
  for (const [line, expected] of [
    [4, "- [x] Call landlord"],
    [6, "  - [ ] Outline"],
    [8, "    * [x] read Smith 2024"],
    [9, "- [x] Plain bullet"],
    [12, "- [ ] Upper-case X"],
    [22, "+ [x] Tax return"],
  ]) {
    const next = outline.toggled(file, line).split("\n");
    assert.equal(next[line], expected);
    assert.deepEqual(next.filter((_, i) => i !== line), lines.filter((_, i) => i !== line));
  }
  assert.equal(outline.toggled(outline.toggled(file, 4), 4), file);
});

test("toggled refuses a line that is not a bullet", () => {
  assert.throws(() => outline.toggled(file, 3), /Line 4 of the TODO file is not a bullet: # Today/);
  assert.throws(() => outline.toggled(file, 999), /Line 1000/);
});
