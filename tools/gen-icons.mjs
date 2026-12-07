#!/usr/bin/env node
// gamut icon codegen: icons/src/<category>/<name>.svg → src/gamut/ui/icons/<category>.gleam
//
// Validates every source against the gamut icon grammar (DESIGN.md):
//   - root: viewBox="0 0 24 24", fill="none", stroke="currentColor",
//     stroke-width="2", round caps + joins
//   - children: only <path> elements with a single `d` attribute (paths stay
//     unmerged so per-subpath draw-on animation remains possible)
//   - all path endpoints stay inside the 24px grid; a 1px safe zone is
//     counted as a warning (not enforced — some glyphs deliberately touch it)
//   - straight horizontal and vertical strokes sit on the 0.5px grid
//   - optical size: the longest side of the drawn box is 16–18px (12px for
//     the compact marks) and the box is centered within 1.5px
//   - kebab-case file names
//
// Emits one typed Gleam function per icon. Unused icons are tree-shaken at
// the function level by any ES-module bundler.
//
// Run: node tools/gen-icons.mjs (--check validates without writing,
// --stats prints each icon's drawn box, --verbose lists safe-zone warnings)

import { execFileSync } from "node:child_process";
import { readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const SRC = fileURLToPath(new URL("../icons/src", import.meta.url));
const OUT = fileURLToPath(new URL("../src/gamut/ui/icons/", import.meta.url));
const CHECK_ONLY = process.argv.includes("--check");
const STATS = process.argv.includes("--stats");
const VERBOSE = process.argv.includes("--verbose") || STATS;

const ROOT_ATTRS = {
  viewBox: "0 0 24 24",
  fill: "none",
  stroke: "currentColor",
  "stroke-width": "2",
  "stroke-linecap": "round",
  "stroke-linejoin": "round",
};

// Discoverability aliases emitted after the canonical function.
const ALIASES = {
  x: ["close"],
  pencil: ["edit"],
  cog: ["settings"],
  trash: ["delete"],
  mail: ["email"],
  loader: ["spinner"],
  "more-horizontal": ["more"],
};

const errors = [];
let warnings = 0;

function parseAttrs(text) {
  const attrs = {};
  for (const m of text.matchAll(/([a-zA-Z-]+)="([^"]*)"/g)) attrs[m[1]] = m[2];
  return attrs;
}

// Flattens an SVG elliptical arc to points on the curve (SVG 1.1 F.6.5).
function arcPoints(x1, y1, rx, ry, rot, large, sweep, x2, y2) {
  // Identical endpoints draw nothing (SVG 1.1 F.6.2).
  if (x1 === x2 && y1 === y2) return [];
  const phi = (rot * Math.PI) / 180, cos = Math.cos(phi), sin = Math.sin(phi);
  const dx = (x1 - x2) / 2, dy = (y1 - y2) / 2;
  const x1p = cos * dx + sin * dy, y1p = -sin * dx + cos * dy;
  rx = Math.abs(rx); ry = Math.abs(ry);
  const lambda = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry);
  if (lambda > 1) { rx *= Math.sqrt(lambda); ry *= Math.sqrt(lambda); }
  const num = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p;
  const den = rx * rx * y1p * y1p + ry * ry * x1p * x1p;
  const k = (large === sweep ? -1 : 1) * Math.sqrt(Math.max(0, num / den));
  const cxp = (k * rx * y1p) / ry, cyp = (-k * ry * x1p) / rx;
  const cx = cos * cxp - sin * cyp + (x1 + x2) / 2;
  const cy = sin * cxp + cos * cyp + (y1 + y2) / 2;
  const angle = (ux, uy, vx, vy) =>
    Math.atan2(ux * vy - uy * vx, ux * vx + uy * vy);
  const t1 = angle(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry);
  let dt = angle((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry);
  if (!sweep && dt > 0) dt -= 2 * Math.PI;
  if (sweep && dt < 0) dt += 2 * Math.PI;
  const pts = [];
  for (let n = 1; n <= 24; n++) {
    const t = t1 + (dt * n) / 24;
    pts.push([
      cx + rx * Math.cos(t) * cos - ry * Math.sin(t) * sin,
      cy + rx * Math.cos(t) * sin + ry * Math.sin(t) * cos,
    ]);
  }
  return pts;
}

// Reads a command's numbers. In an arc, the two flags are single digits
// and may run into the next number ("0 013 3" is flags 0, 1 then 3 3).
// Returns null when anything in the text is not a number: a browser stops
// drawing at that point, so the icon would be incomplete.
function parseNumbers(text, isArc) {
  const number = /\s*,?\s*([-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)/y;
  const flag = /\s*,?\s*([01])/y;
  const nums = [];
  let at = 0;
  for (;;) {
    const re = isArc && (nums.length % 7 === 3 || nums.length % 7 === 4) ? flag : number;
    re.lastIndex = at;
    const m = re.exec(text);
    if (!m) break;
    nums.push(parseFloat(m[1]));
    at = re.lastIndex;
  }
  if (text.slice(at).trim() !== "") return null;
  return nums;
}

const onHalfGrid = (n) => Math.abs(n * 2 - Math.round(n * 2)) < 1e-6;

// Walks path data, tracking the cursor so relative commands validate as
// absolute points. Checks three things:
//   - every endpoint stays inside the 24px grid (safe zone is a warning);
//   - a straight horizontal or vertical segment has its fixed coordinate on
//     the 0.5px grid, so its edges land on whole or half pixels at 24px;
//   - the drawn curve (flattened, control points excluded) is added to
//     `box`, the icon's stroke-centerline bounding box.
function checkPath(name, d, box) {
  let cx = 0, cy = 0, sx = 0, sy = 0;
  let px = 0, py = 0; // last control point, for S and T
  let family = ""; // "c" or "q" when the previous segment was that curve
  const grow = (x, y) => {
    box.minX = Math.min(box.minX, x); box.maxX = Math.max(box.maxX, x);
    box.minY = Math.min(box.minY, y); box.maxY = Math.max(box.maxY, y);
  };
  const visit = (x, y) => {
    if (x < 0 || x > 24 || y < 0 || y > 24) {
      errors.push(`${name}: point (${x}, ${y}) leaves the 24px grid`);
    } else if (x < 1 || x > 23 || y < 1 || y > 23) {
      warnings++;
      if (VERBOSE) console.warn(`  warn ${name}: point (${x}, ${y}) inside the 1px safe zone`);
    }
  };
  const line = (x, y) => {
    const r = (n) => Math.round(n * 1000) / 1000;
    if (Math.abs(x - cx) < 1e-6 && Math.abs(y - cy) > 0.05 && !onHalfGrid(x)) {
      errors.push(`${name}: vertical segment at x=${r(x)} is off the 0.5px grid`);
    }
    if (Math.abs(y - cy) < 1e-6 && Math.abs(x - cx) > 0.05 && !onHalfGrid(y)) {
      errors.push(`${name}: horizontal segment at y=${r(y)} is off the 0.5px grid`);
    }
    cx = x; cy = y; px = x; py = y; family = ""; visit(x, y); grow(x, y);
  };
  const bezier = (p) => {
    // p: [[x,y] ...] control polygon starting at the cursor
    for (let n = 1; n <= 24; n++) {
      let pts = p;
      const t = n / 24;
      while (pts.length > 1) {
        pts = pts.slice(1).map((q, j) => [
          pts[j][0] + (q[0] - pts[j][0]) * t,
          pts[j][1] + (q[1] - pts[j][1]) * t,
        ]);
      }
      grow(pts[0][0], pts[0][1]);
    }
    const end = p[p.length - 1], ctl = p[p.length - 2];
    cx = end[0]; cy = end[1]; px = ctl[0]; py = ctl[1]; visit(cx, cy);
    family = p.length === 4 ? "c" : "q";
  };
  // S and T mirror the previous control point only after a curve of their
  // own family; otherwise the control point is the current point.
  const mirror = (f) => (family === f ? [2 * cx - px, 2 * cy - py] : [cx, cy]);
  const unknown = d.match(/[^MmLlHhVvCcSsQqTtAaZzeE\d\s.,+-]/);
  if (unknown) errors.push(`${name}: unvalidated path command '${unknown[0]}'`);
  if (!/^\s*[Mm]/.test(d)) errors.push(`${name}: path data must start with a move`);
  for (const [, cmd, args] of d.matchAll(/([MmLlHhVvCcSsQqTtAaZz])([^MmLlHhVvCcSsQqTtAaZz]*)/g)) {
    if (cmd.toLowerCase() === "z") {
      // Closing draws a straight line back to the subpath start.
      if (cx !== sx || cy !== sy) line(sx, sy);
      px = cx; py = cy; family = "";
      if (args.trim() !== "") errors.push(`${name}: unexpected '${args.trim()}' after ${cmd}`);
      continue;
    }
    const nums = parseNumbers(args, cmd.toLowerCase() === "a");
    if (nums === null) {
      errors.push(`${name}: malformed numbers in '${cmd}${args.trim()}'`);
      continue;
    }
    const rel = cmd === cmd.toLowerCase();
    const c = cmd.toLowerCase();
    const X = (n) => (rel ? cx + n : n), Y = (n) => (rel ? cy + n : n);
    if (c === "m") {
      for (let j = 0; j + 1 < nums.length; j += 2) {
        const x = X(nums[j]), y = Y(nums[j + 1]);
        if (j === 0) { cx = x; cy = y; sx = x; sy = y; px = x; py = y; family = ""; visit(x, y); grow(x, y); }
        else line(x, y);
      }
    } else if (c === "l") {
      for (let j = 0; j + 1 < nums.length; j += 2) line(X(nums[j]), Y(nums[j + 1]));
    } else if (c === "h") {
      for (const n of nums) line(X(n), cy);
    } else if (c === "v") {
      for (const n of nums) line(cx, Y(n));
    } else if (c === "a") {
      for (let j = 0; j + 6 < nums.length; j += 7) {
        const x = X(nums[j + 5]), y = Y(nums[j + 6]);
        // A zero radius draws a straight line (SVG 1.1 F.6.2).
        if (nums[j] === 0 || nums[j + 1] === 0) { line(x, y); continue; }
        for (const [ax, ay] of arcPoints(cx, cy, nums[j], nums[j + 1], nums[j + 2], nums[j + 3], nums[j + 4], x, y)) grow(ax, ay);
        cx = x; cy = y; px = x; py = y; family = ""; visit(x, y); grow(x, y);
      }
    } else if (c === "c") {
      for (let j = 0; j + 5 < nums.length; j += 6) {
        bezier([[cx, cy], [X(nums[j]), Y(nums[j + 1])], [X(nums[j + 2]), Y(nums[j + 3])], [X(nums[j + 4]), Y(nums[j + 5])]]);
      }
    } else if (c === "s") {
      for (let j = 0; j + 3 < nums.length; j += 4) {
        bezier([[cx, cy], mirror("c"), [X(nums[j]), Y(nums[j + 1])], [X(nums[j + 2]), Y(nums[j + 3])]]);
      }
    } else if (c === "q") {
      for (let j = 0; j + 3 < nums.length; j += 4) {
        bezier([[cx, cy], [X(nums[j]), Y(nums[j + 1])], [X(nums[j + 2]), Y(nums[j + 3])]]);
      }
    } else if (c === "t") {
      for (let j = 0; j + 1 < nums.length; j += 2) {
        bezier([[cx, cy], mirror("q"), [X(nums[j]), Y(nums[j + 1])]]);
      }
    }
  }
}

// Optical size gate. Measured on the stroke centerline (the ink is 2px
// larger): the longest side of an icon's bounding box must be 16–18px, and
// the box must be centered within 1.5px. Simple marks that are drawn small
// on purpose are listed in COMPACT and only need a longest side of 12px.
const SIZE_MIN = 16, SIZE_MAX = 18, COMPACT_MIN = 12, CENTER_TOLERANCE = 1.5;
const COMPACT = new Set([
  "check", "minus", "plus", "x", "more-horizontal", "more-vertical",
  "grip-vertical", "chevron-down", "chevron-left", "chevron-right",
  "chevron-up", "chevrons-up-down", "chevrons-left", "chevrons-right",
  "arrow-up-right",
]);

function checkOpticalSize(label, name, box) {
  const w = box.maxX - box.minX, h = box.maxY - box.minY;
  const dx = (box.minX + box.maxX) / 2 - 12, dy = (box.minY + box.maxY) / 2 - 12;
  const f = (n) => n.toFixed(1);
  if (STATS) console.log(`  ${label.padEnd(34)} ${f(w).padStart(5)} x ${f(h).padStart(5)}  offset ${f(dx)}, ${f(dy)}`);
  const longest = Math.max(w, h);
  const min = COMPACT.has(name) ? COMPACT_MIN : SIZE_MIN;
  if (longest < min - 0.05 || longest > SIZE_MAX + 0.05) {
    errors.push(`${label}: longest side is ${f(longest)}px, expected ${min}–${SIZE_MAX}px`);
  }
  if (Math.abs(dx) > CENTER_TOLERANCE + 0.05 || Math.abs(dy) > CENTER_TOLERANCE + 0.05) {
    errors.push(`${label}: drawn ${f(dx)}, ${f(dy)}px off center, limit is ${CENTER_TOLERANCE}px`);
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
    const box = { minX: Infinity, maxX: -Infinity, minY: Infinity, maxY: -Infinity };
    for (const m of source.matchAll(/<path([^>]*?)\/?>/g)) {
      const attrs = parseAttrs(m[1]);
      const keys = Object.keys(attrs);
      if (keys.length !== 1 || keys[0] !== "d") {
        errors.push(`${category}/${name}: <path> must carry only a d attribute`);
        continue;
      }
      checkPath(`${category}/${name}`, attrs.d, box);
      paths.push(attrs.d);
    }
    if (paths.length === 0) errors.push(`${category}/${name}: no path data`);
    else checkOpticalSize(`${category}/${name}`, name, box);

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
