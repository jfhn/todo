.pragma library
// The TODO file as data. It uses no Qt, so node can test it alone.
//
// The file has one heading per tab (`# Today`, `# Week`, `# Month`) and a markdown bullet list
// under each. Any other heading ends the tab above it. Lines that are not bullets are ignored.
//
// An Item is { text, done, line, children }. `line` is its 0-based line in the file, which is
// how `toggled` finds it again.

const titles = ["Today", "Week", "Month"];

const template = "# Today\n\n# Week\n\n# Month\n";

const heading = /^#+\s+(.*?)\s*$/;
const bullet = /^(\s*)([-*+]\s+)(?:\[([ xX])\]\s+)?(.*)$/;

function parse(text) {
  const sections = titles.map(title => ({ "title": title, "items": [] }));
  let section = null;
  // The open ancestors of the next bullet, innermost last: [{ indent, item }].
  let ancestors = [];
  text.split("\n").forEach((line, index) => {
    const title = heading.exec(line);
    if (title !== null) {
      section = sections.find(s => s.title.toLowerCase() === title[1].toLowerCase()) ?? null;
      ancestors = [];
      return;
    }
    const parts = bullet.exec(line);
    if (section === null || parts === null)
      return;
    const indent = parts[1].replace(/\t/g, "    ").length;
    const item = { "text": parts[4], "done": parts[3] === "x" || parts[3] === "X", "line": index, "children": [] };
    while (ancestors.length > 0 && ancestors[ancestors.length - 1].indent >= indent)
      ancestors.pop();
    const siblings = ancestors.length > 0 ? ancestors[ancestors.length - 1].item.children : section.items;
    siblings.push(item);
    ancestors.push({ "indent": indent, "item": item });
  });
  return sections;
}

// The rows the panel shows: the items depth-first, without the children of collapsed items.
// A row's key is its path of texts, like "Today/Thesis/Outline", and `collapsed` holds the keys
// of collapsed rows.
// Qt's JavaScript engine has no Array.prototype.flatMap.
function rows(items, collapsed, parentKey, depth) {
  const result = [];
  for (const item of items) {
    const key = parentKey + "/" + item.text;
    const closed = collapsed[key] === true;
    result.push({ "text": item.text, "done": item.done, "line": item.line, "depth": depth, "key": key, "hasChildren": item.children.length > 0, "collapsed": closed });
    if (!closed)
      result.push(...rows(item.children, collapsed, key, depth + 1));
  }
  return result;
}

// The file's text with the bullet on `line` checked or unchecked. A bullet without a checkbox
// counts as open, so toggling it adds a checked one.
function toggled(text, line) {
  const lines = text.split("\n");
  const parts = bullet.exec(lines[line] ?? "");
  if (parts === null)
    throw new Error("Line " + (line + 1) + " of the TODO file is not a bullet: " + lines[line]);
  const done = parts[3] === "x" || parts[3] === "X";
  lines[line] = parts[1] + parts[2] + (done ? "[ ] " : "[x] ") + parts[4];
  return lines.join("\n");
}
