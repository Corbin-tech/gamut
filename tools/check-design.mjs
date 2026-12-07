#!/usr/bin/env node
// gamut design gates — the CI-enforceable rules from DESIGN.md.
// Run: node tools/check-design.mjs   (exits non-zero on any failure)
//
//   1. contrast — WCAG 2.x ratios over the semantic token pairs, computed in
//                 linear sRGB luminance, for light + dark + every brand
//                 preset. oklch out-of-gamut values are clamped to sRGB
//                 (matching browser behaviour closely enough for gating).
//   2. fluid     — every clamp() token obeys max ≤ 2.5 × min (zoom safety).
//   3. grammar   — component CSS consumes only existing tokens, never
//                 primitive scales; no gradients, no backdrop-filter; radius
//                 and shadow must flow through tokens; transition durations
//                 must use the motion tokens; infinite animations must have
//                 an explicit reduced-motion stop.
//   4. rtl       — component CSS uses logical properties (inline-start /
//                 inline-end), so layouts mirror under dir="rtl". A line
//                 that must stay physical carries a /* rtl-ok: why */ note.

import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = fileURLToPath(new URL("..", import.meta.url));
const failures = [];

const fail = (gate, msg) => {
  failures.push(`[${gate}] ${msg}`);
  console.error(`  ✗ ${msg}`);
};

// ---------------------------------------------------------------- parsing

function stripComments(css) {
  return css.replace(/\/\*[\s\S]*?\*\//g, "");
}

// Extract style blocks at any nesting depth under @media/@layer/@supports.
// Each block: { selector, body, chain: [outer preludes..., own prelude] }
function extractBlocks(cssText) {
  const src = stripComments(cssText);
  const blocks = [];
  function walk(text, chain) {
    let i = 0;
    while (i < text.length) {
      const open = text.indexOf("{", i);
      if (open === -1) break;
      const prelude = text.slice(i, open).trim();
      let depth = 1;
      let j = open + 1;
      while (j < text.length && depth > 0) {
        if (text[j] === "{") depth++;
        else if (text[j] === "}") depth--;
        j++;
      }
      const body = text.slice(open + 1, j - 1);
      if (/^@(media|layer|supports)/.test(prelude)) {
        walk(body, [...chain, prelude]);
      } else if (prelude) {
        blocks.push({
          selector: prelude.replace(/\s+/g, " "),
          body,
          chain: [...chain, prelude],
        });
      }
      i = j;
    }
  }
  walk(src, []);
  return blocks;
}

function declsOf(body) {
  const out = {};
  for (const m of body.matchAll(/(--[a-zA-Z0-9-]+)\s*:\s*([^;]+);/g)) {
    out[m[1]] = m[2].trim();
  }
  return out;
}

// ---------------------------------------------------------------- color math

function parseOklch(str) {
  const m = str.match(/oklch\(\s*([\d.]+)\s+([\d.]+)\s+([\d.]+)\s*\)/);
  return m ? { L: +m[1], C: +m[2], H: +m[3] } : null;
}

function oklchToLinearRgb({ L, C, H }) {
  const rad = (H * Math.PI) / 180;
  const a = C * Math.cos(rad);
  const b = C * Math.sin(rad);
  // OKLab → LMS (cube, per Ottosson's inverse) → linear sRGB.
  const l = Math.pow(L + 0.3963377774 * a + 0.2158037573 * b, 3);
  const m = Math.pow(L - 0.1055613458 * a - 0.0638541728 * b, 3);
  const s = Math.pow(L - 0.0894841775 * a - 1.291485548 * b, 3);
  const clamp01 = (v) => Math.min(1, Math.max(0, v));
  return [
    clamp01(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    clamp01(-1.2684380046 * l + 2.6097574011 * m - 0.3413193974 * s),
    clamp01(-0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s),
  ];
}

function hexToLinearRgb(hex) {
  const h = hex.replace("#", "");
  const full = h.length === 3 ? h.split("").map((c) => c + c).join("") : h;
  const chan = [0, 2, 4].map((i) => parseInt(full.slice(i, i + 2), 16) / 255);
  const lin = (c) => (c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4));
  return chan.map(lin);
}

const luminance = ([r, g, b]) => 0.2126 * r + 0.7152 * g + 0.0722 * b;

function contrast(a, b) {
  const la = luminance(a) + 0.05;
  const lb = luminance(b) + 0.05;
  return Math.max(la, lb) / Math.min(la, lb);
}

// ---------------------------------------------------------------- theme model

// primitives[mode][--token] = oklch triple (from the generated scales file)
function parsePrimitiveModes(file) {
  const blocks = extractBlocks(readFileSync(file, "utf8"));
  const light = {};
  const dark = {};
  for (const b of blocks) {
    const isDark =
      b.selector.includes('[data-theme="dark"]') ||
      (b.chain.some((c) => c.includes("prefers-color-scheme: dark")) &&
        b.selector.includes(':not([data-theme="light"])'));
    for (const [k, v] of Object.entries(declsOf(b.body))) {
      const ok = parseOklch(v);
      if (!ok) continue;
      (isDark ? dark : light)[k] = ok;
    }
  }
  return { light, dark };
}

// Semantic declarations from the tokens layer of the entry stylesheet,
// split into root (light) defaults and dark overrides.
function parseSemantic(file) {
  const blocks = extractBlocks(readFileSync(file, "utf8"));
  const root = {};
  const dark = {};
  for (const b of blocks) {
    if (!b.chain.some((c) => c.includes("gamut.tokens"))) continue;
    const isDark =
      b.selector.includes('[data-theme="dark"]') ||
      (b.chain.some((c) => c.includes("prefers-color-scheme: dark")) &&
        b.selector.includes(':not([data-theme="light"])'));
    for (const [k, v] of Object.entries(declsOf(b.body))) {
      (isDark ? dark : root)[k] = v;
    }
  }
  return { root, dark };
}

function resolveColor(name, sem, prim, seen = new Set()) {
  if (seen.has(name)) return null;
  seen.add(name);
  const value = sem[name] ?? prim[name];
  if (value === undefined) return null;
  // Primitives are pre-parsed oklch objects; semantics are value strings.
  if (typeof value === "object" && value !== null && "L" in value) {
    return oklchToLinearRgb(value);
  }
  const v = value.trim();
  const varRef = v.match(/^var\((--[a-zA-Z0-9-]+)\)$/);
  if (varRef) return resolveColor(varRef[1], sem, prim, seen);
  if (v.startsWith("#")) return hexToLinearRgb(v);
  const ok = parseOklch(v);
  if (ok) return oklchToLinearRgb(ok);
  return null; // color-mix(), keywords — excluded from gated pairs
}

// ---------------------------------------------------------------- gate 1

function contrastGate() {
  console.log("\n── contrast matrix ──");
  const prim = parsePrimitiveModes(join(ROOT, "priv/static/gamut-scales.css"));
  const sem = parseSemantic(join(ROOT, "priv/static/gamut.css"));
  const brands = readdirSync(join(ROOT, "priv/static/brands"))
    .filter((f) => f.endsWith(".css"))
    .map((f) => f.replace(".css", ""));
  const brandPrims = {};
  for (const name of brands) {
    brandPrims[name] = parsePrimitiveModes(
      join(ROOT, `priv/static/brands/${name}.css`),
    );
  }

  const themes = [
    { label: "light", mode: "light", brand: null },
    { label: "dark", mode: "dark", brand: null },
    ...brands.flatMap((b) => [
      { label: `light+${b}`, mode: "light", brand: b },
      { label: `dark+${b}`, mode: "dark", brand: b },
    ]),
  ];

  const textPairs = [
    ["text", "bg-app"], ["text", "surface"],
    ["text-muted", "bg-app"], ["text-muted", "surface"],
    ["primary-fg", "primary"], ["primary-fg", "primary-hover"],
    ["primary-text", "primary-subtle"],
  ];
  for (const tone of ["success", "warning", "danger", "info"]) {
    textPairs.push([`${tone}-fg`, tone], [`${tone}-fg`, `${tone}-hover`], [`${tone}-text`, `${tone}-subtle`]);
  }
  const uiPairs = [["ring-color", "bg-app"], ["ring-color", "surface"]];

  let checked = 0;
  for (const theme of themes) {
    const p = { ...prim[theme.mode] };
    if (theme.brand) Object.assign(p, brandPrims[theme.brand][theme.mode]);
    const s = theme.mode === "dark" ? { ...sem.root, ...sem.dark } : { ...sem.root };
    const get = (name) => resolveColor(`--gamut-${name}`, s, p);
    for (const [fg, bg, need] of [
      ...textPairs.map(([a, b]) => [a, b, 4.5]),
      ...uiPairs.map(([a, b]) => [a, b, 3.0]),
    ]) {
      const fgC = get(fg);
      const bgC = get(bg);
      checked++;
      if (!fgC || !bgC) {
        fail("contrast", `${theme.label}: ${fg} on ${bg} — unresolvable token (skipped)`);
        continue;
      }
      const ratio = contrast(fgC, bgC);
      if (ratio < need) {
        fail("contrast", `${theme.label}: ${fg} on ${bg} = ${ratio.toFixed(2)}:1 (needs ${need}:1)`);
      }
    }
  }
  console.log(`  ${checked} pairs checked across ${themes.length} themes`);
}

// ---------------------------------------------------------------- gate 2

function fluidGate() {
  console.log("\n── fluid scales ──");
  const css = readFileSync(join(ROOT, "priv/static/gamut.css"), "utf8");
  let checked = 0;
  for (const m of css.matchAll(/clamp\(([^)]+)\)/g)) {
    const parts = m[1].split(",").map((s) => s.trim());
    if (parts.length !== 3) continue;
    const px = (v) => {
      const rem = v.match(/^([\d.]+)rem$/);
      if (rem) return +rem[1] * 16;
      const p = v.match(/^([\d.]+)px$/);
      if (p) return +p[1];
      return null;
    };
    const min = px(parts[0]);
    const max = px(parts[2]);
    if (min === null || max === null || min === 0) continue;
    checked++;
    if (max / min > 2.5) {
      fail("fluid", `clamp(${parts[0]}, …, ${parts[2]}): max/min = ${(max / min).toFixed(2)} > 2.5`);
    }
  }
  console.log(`  ${checked} clamp() tokens checked (max ≤ 2.5 × min)`);
}

// ---------------------------------------------------------------- gate 3

function grammarGate() {
  console.log("\n── component grammar ──");
  const dir = join(ROOT, "priv/static/components");
  const files = readdirSync(dir).filter((f) => f.endsWith(".css"));

  const defined = new Set();
  const gamutCss = readFileSync(join(ROOT, "priv/static/gamut.css"), "utf8");
  for (const m of gamutCss.matchAll(/(--[a-zA-Z0-9-]+)\s*:/g)) defined.add(m[1]);
  const scalesCss = readFileSync(join(ROOT, "priv/static/gamut-scales.css"), "utf8");
  for (const m of scalesCss.matchAll(/(--[a-zA-Z0-9-]+)\s*:/g)) defined.add(m[1]);

  let checked = 0;
  for (const file of files) {
    const path = join(dir, file);
    const css = readFileSync(path, "utf8");
    for (const m of css.matchAll(/(--[a-zA-Z0-9-]+)\s*:/g)) defined.add(m[1]);
    const hasReducedMotionStop =
      css.includes("prefers-reduced-motion") &&
      (/animation:\s*none/.test(css) || /animation-play-state/.test(css));
    for (const line of css.split("\n")) {
      const t = line.trim();
      checked++;
      if (/var\(--gamut-(gray|accent|success|warning|danger|info)-\d/.test(t)) {
        fail("grammar", `${file}: primitive scale leak — ${t}`);
      }
      if (/gradient\(/.test(t)) fail("grammar", `${file}: gradient — ${t}`);
      if (/backdrop-filter/.test(t)) fail("grammar", `${file}: backdrop-filter — ${t}`);
      if (/^border-radius:/.test(t) && !t.includes("var(")) {
        fail("grammar", `${file}: ad-hoc radius — ${t}`);
      }
      if (/^box-shadow:/.test(t) && !t.includes("var(")) {
        fail("grammar", `${file}: ad-hoc shadow — ${t}`);
      }
      if (/transition[^:]*:/.test(t) && /\d+(\.\d+)?m?s\b/.test(t)) {
        fail("grammar", `${file}: literal transition duration — ${t}`);
      }
      if (/^animation:/.test(t) && /\d+(\.\d+)?s\b/.test(t) && !hasReducedMotionStop) {
        fail("grammar", `${file}: infinite animation without reduced-motion stop — ${t}`);
      }
      if (/font-size:/.test(t) && /vw/.test(t) && !/clamp\(/.test(t)) {
        fail("grammar", `${file}: vw-only font-size — ${t}`);
      }
      for (const v of t.matchAll(/var\((--[a-zA-Z0-9-]+)\)/g)) {
        if (!defined.has(v[1])) fail("grammar", `${file}: unknown token ${v[1]} — ${t}`);
      }
    }
  }
  console.log(`  ${files.length} files, ${checked} lines checked`);
}

// ---------------------------------------------------------------- gate 4

function rtlGate() {
  console.log("\n── right-to-left ──");
  const dir = join(ROOT, "priv/static/components");
  const files = readdirSync(dir).filter((f) => f.endsWith(".css"));
  const physical =
    /(^|[\s{;])((margin|padding|border)-(left|right)|left|right)\s*:|text-align:\s*(left|right)|float:\s*(left|right)|translateX\(/;
  let waived = 0;
  for (const file of files) {
    const source = readFileSync(join(dir, file), "utf8");
    const lines = source.split("\n");
    // Comments out, line breaks kept, so line numbers still match.
    const code = source
      .replace(/\/\*[\s\S]*?\*\//g, (c) => c.replace(/[^\n]/g, " "))
      .split("\n");
    lines.forEach((line, i) => {
      if (!physical.test(code[i])) return;
      if (line.includes("rtl-ok")) {
        waived++;
        return;
      }
      fail("rtl", `${file}:${i + 1}: physical direction — use a logical property: ${line.trim()}`);
    });
  }
  console.log(`  ${files.length} files checked, ${waived} physical lines waived with rtl-ok`);
}

// ---------------------------------------------------------------- run

console.log("gamut design gates");
contrastGate();
fluidGate();
grammarGate();
rtlGate();

if (failures.length > 0) {
  console.error(`\n${failures.length} failure(s).`);
  process.exit(1);
}
console.log("\nAll design gates passed.");
