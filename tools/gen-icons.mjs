#!/usr/bin/env node
// gamut icon codegen: icons/src/<category>/<name>.svg → src/gamut/ui/icons/<category>.gleam
//
// Validates every source against the gamut icon grammar (DESIGN.md):
//   - root: viewBox="0 0 24 24", fill="none", stroke="currentColor",
//     stroke-width="2", round caps + joins
//   - children: only <path> elements with a single `d` attribute (paths stay
//     unmerged so per-subpath draw-on animation remains possible)
//   - all path endpoints stay inside the 24px grid; a 1px safe zone is
//     warned about (not enforced — some glyphs deliberately touch it)
//   - kebab-case file names
//
// Emits one typed Gleam function per icon. Unused icons are tree-shaken at
// the function level by any ES-module bundler.
//
// Run: node tools/gen-icons.mjs (--check validates without writing)

import { execFileSync } from "node:child_process";
import { readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const SRC = fileURLToPath(new URL("../icons/src", import.meta.url));
const OUT = fileURLToPath(new URL("../src/gamut/ui/icons/", import.meta.url));
const CHECK_ONLY = process.argv.includes("--check");

const ROOT_ATTRS = {
  viewBox: "0 0 24 24",
  fill: "none",
  stroke: "currentColor",
  "stroke-width": "2",
  "stroke-linecap": "round",
  "stroke-linejoin": "round",
};

// Discoverability aliases emitted after the canonical function.
const ALIASES = { x: ["close"], pencil: ["edit"] };

const errors = [];
let warnings = 0;

function parseAttrs(text) {
  const attrs = {};
  for (const m of text.matchAll(/([a-zA-Z-]+)="([^"]*)"/g)) attrs[m[1]] = m[2];
  return attrs;
}

// Walks path data, tracking the cursor so relative commands validate as
// absolute points. Control points are skipped (they may sit off-grid).
function checkPath(name, d) {
  const tokens = d.match(/[a-zA-Z]|-?\d*\.?\d+/g) || [];
  let cx = 0, cy = 0, i = 0, cmd = "";
  const visit = (x, y) => {
    if (x < 0 || x > 24 || y < 0 || y > 24) {
      errors.push(`${name}: point (${x}, ${y}) leaves the 24px grid`);
    } else if (x < 1 || x > 23 || y < 1 || y > 23) {
      warnings++;
      console.warn(`  warn ${name}: point (${x}, ${y}) inside the 1px safe zone`);
    }
  };
  while (i < tokens.length) {
    if (/[a-zA-Z]/.test(tokens[i])) { cmd = tokens[i]; i++; continue; }
    const nums = [];
    while (i < tokens.length && !/[a-zA-Z]/.test(tokens[i])) nums.push(parseFloat(tokens[i++]));
    const rel = cmd === cmd.toLowerCase();
    const c = cmd.toLowerCase();
    const advance = (dx, dy) => { cx = rel ? cx + dx : dx; cy = rel ? cy + dy : dy; visit(cx, cy); };
    if (c === "m" || c === "l") {
      for (let j = 0; j + 1 < nums.length; j += 2) advance(nums[j], nums[j + 1]);
    } else if (c === "h") {
      for (const n of nums) { cx = rel ? cx + n : n; visit(cx, cy); }
    } else if (c === "v") {
      for (const n of nums) { cy = rel ? cy + n : n; visit(cx, cy); }
    } else if (c === "a") {
      for (let j = 0; j + 6 < nums.length + 1; j += 7) advance(nums[j + 5], nums[j + 6]);
    } else if (c === "c") {
      for (let j = 0; j + 5 < nums.length; j += 6) advance(nums[j + 4], nums[j + 5]);
    } else if (c === "s" || c === "q" || c === "t") {
      for (let j = 0; j + 3 < nums.length; j += 4) advance(nums[j + 2], nums[j + 3]);
    } else if (c !== "z") {
      errors.push(`${name}: unvalidated path command '${cmd}'`);
    }
  }
}

const KEBAB = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const fnName = (kebab) => kebab.replace(/-/g, "_");

const categories = readdirSync(SRC, { withFileTypes: true })
  .filter((d) => d.isDirectory())
  .map((d) => d.name)
  .sort();

let iconCount = 0;
const catalog = [];
for (const category of categories) {
  const fns = [];
  const files = readdirSync(join(SRC, category)).filter((f) => f.endsWith(".svg")).sort();

  for (const file of files) {
    const name = file.replace(/\.svg$/, "");
    if (!KEBAB.test(name)) errors.push(`${category}/${name}: name is not kebab-case`);
    const source = readFileSync(join(SRC, category, file), "utf8");

    const root = source.match(/<svg([^>]*)>/);
    if (!root) { errors.push(`${category}/${name}: no <svg> root`); continue; }
    const rootAttrs = parseAttrs(root[1]);
    for (const [k, v] of Object.entries(ROOT_ATTRS)) {
      if (rootAttrs[k] !== v) errors.push(`${category}/${name}: root ${k} must be "${v}"`);
    }

    const descMatch = source.match(/<!--\s*desc:\s*(.+?)\s*-->/);
    const desc = descMatch ? descMatch[1] : name;

    const paths = [];
    for (const m of source.matchAll(/<path([^>]*?)\/?>/g)) {
      const attrs = parseAttrs(m[1]);
      const keys = Object.keys(attrs);
      if (keys.length !== 1 || keys[0] !== "d") {
        errors.push(`${category}/${name}: <path> must carry only a d attribute`);
        continue;
      }
      checkPath(`${category}/${name}`, attrs.d);
      paths.push(attrs.d);
    }
    if (paths.length === 0) errors.push(`${category}/${name}: no path data`);

    iconCount++;
    catalog.push([category, name, fnName(name)]);
    const call = paths.length === 1
      ? `  icon.icon(attrs, [icon.glyph("${paths[0]}")])`
      : `  icon.icon(\n    attrs,\n    [\n${paths.map((p) => `      icon.glyph("${p}"),`).join("\n")}\n    ],\n  )`;
    fns.push(
      `/// \`${name}\` — ${desc}\npub fn ${fnName(name)}(attrs: List(Attribute(msg))) -> Element(msg) {\n${call}\n}\n`,
    );
    for (const alias of ALIASES[name] ?? []) {
      if (!KEBAB.test(alias)) errors.push(`${category}/${name}: alias '${alias}' is not kebab-case`);
      iconCount++;
      fns.push(
        `/// Alias of \`${name}\`.\npub fn ${fnName(alias)}(attrs: List(Attribute(msg))) -> Element(msg) {\n  ${fnName(name)}(attrs)\n}\n`,
      );
    }
  }

  const module = `//// Generated by tools/gen-icons.mjs from icons/src/${category} — do not edit by hand.
//// gamut icon grammar: 24px grid, 2px round stroke, currentColor (see DESIGN.md).

import gamut/ui/icons/icon
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}

${fns.join("\n")}`;
  if (!CHECK_ONLY) {
    writeFileSync(join(OUT, `${category}.gleam`), module);
  }
  console.log(`${category}: ${files.length} icons ${CHECK_ONLY ? "validated" : `→ ${category}.gleam`}`);
}

if (errors.length > 0) {
  console.error(`\n${errors.length} grammar error(s):`);
  for (const e of errors) console.error(`  ✗ ${e}`);
  process.exit(1);
}

if (!CHECK_ONLY) {
  const imports = categories.map((c) => `import gamut/ui/icons/${c}`).join("\n");
  const entries = catalog
    .map(([cat, name, fn]) => `    Icon("${name}", ${cat}.${fn}),`)
    .join("\n");
  writeFileSync(
    join(OUT, "catalog.gleam"),
    `//// Icon catalog — every generated icon in one list.
//// For docs, showcase apps, and tooling. Importing it pulls every icon
//// into your bundle: do not use it in production code.

import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
${imports}

/// A named icon render function.
pub type Icon(msg) {
  Icon(name: String, render: fn(List(Attribute(msg))) -> Element(msg))
}

/// All generated icons, sorted by category then name.
pub fn all() -> List(Icon(msg)) {
  [
${entries}
  ]
}
`,
  );
  console.log("wrote src/gamut/ui/icons/catalog.gleam");

  // Emit gleam-formatted output so `gleam format --check` and the CI sync
  // check agree.
  execFileSync("gleam", ["format", OUT], { stdio: "inherit" });
}
console.log(`\n${iconCount} icons ${CHECK_ONLY ? "validated" : "→ functions generated"} (${warnings} safe-zone warnings).`);
