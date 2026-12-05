#!/usr/bin/env node
// Builds icons/preview.html — every icon rendered inline, labeled, with a
// light/dark toggle, for visual QA of the set. Dev-only; the output is
// gitignored. Run: node tools/gen-preview.mjs

import { readdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const SRC = fileURLToPath(new URL("../icons/src", import.meta.url));
const OUT = fileURLToPath(new URL("../icons/preview.html", import.meta.url));

const groups = [];
for (const category of readdirSync(SRC, { withFileTypes: true })
  .filter((d) => d.isDirectory())
  .map((d) => d.name)
  .sort()) {
  const icons = [];
  for (const file of readdirSync(join(SRC, category)).filter((f) => f.endsWith(".svg")).sort()) {
    const name = file.replace(/\.svg$/, "");
    const svg = readFileSync(join(SRC, category, file), "utf8").trim();
    icons.push(
      `<figure title="${name}">${svg}<figcaption>${name}</figcaption></figure>`,
    );
  }
  groups.push(
    `<section><h2>${category} <span>(${icons.length})</span></h2><div class="grid">${icons.join("")}</div></section>`,
  );
}

const count = groups.reduce((n, g) => n + (g.match(/<figure/g) || []).length, 0);

const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>gamut icons — ${count} glyphs</title>
<style>
  :root { color-scheme: light dark; }
  body { margin: 0 auto; max-width: 1100px; padding: 2rem 1.5rem 4rem;
    font: 14px/1.5 ui-sans-serif, system-ui, sans-serif;
    background: oklch(0.985 0 0); color: oklch(0.2 0 0); }
  [data-theme="dark"] body { background: oklch(0.17 0 0); color: oklch(0.93 0 0); }
  header { display: flex; justify-content: space-between; align-items: baseline; }
  h1 { font-size: 1.4rem; margin: 0; }
  h2 { font-size: 1rem; margin: 2rem 0 0.75rem; text-transform: capitalize; }
  h2 span { color: inherit; opacity: 0.45; font-weight: 400; }
  button { font: inherit; padding: 0.25rem 0.75rem; border-radius: 6px; cursor: pointer;
    border: 1px solid oklch(0.7 0 0); background: transparent; color: inherit; }
  .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(72px, 1fr)); gap: 0.5rem; }
  figure { margin: 0; display: flex; flex-direction: column; align-items: center; gap: 0.4rem;
    padding: 0.75rem 0.25rem; border-radius: 8px; }
  figure:hover { background: oklch(0.5 0 0 / 0.08); }
  svg { width: 24px; height: 24px; display: block; }
  figcaption { font-size: 0.68rem; opacity: 0.55; text-align: center; max-width: 72px;
    overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
</style>
</head>
<body>
<header>
  <h1>gamut icons — ${count} glyphs</h1>
  <button onclick="document.documentElement.dataset.theme =
    document.documentElement.dataset.theme === 'dark' ? '' : 'dark'">light / dark</button>
</header>
${groups.join("\n")}
</body>
</html>
`;

writeFileSync(OUT, html);
console.log(`wrote icons/preview.html (${count} icons)`);
