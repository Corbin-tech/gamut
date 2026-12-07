#!/usr/bin/env node
// Bundles priv/static/gamut.css and everything it @imports into one
// minified file, priv/static/gamut.min.css: one request instead of one per
// component. The cascade is unchanged: an `@import … layer(x)` becomes
// `@layer x { … }` at the same position, so layer order and source order
// are identical to the unbundled entry.
//
// Run: node tools/gen-bundle.mjs

import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const ROOT = fileURLToPath(new URL("..", import.meta.url));
const ENTRY = join(ROOT, "priv/static/gamut.css");
const OUT = join(ROOT, "priv/static/gamut.min.css");

const IMPORT = /@import\s+url\("([^"]+)"\)(?:\s+layer\(([^)]+)\))?\s*;/g;

function inline(file) {
  return readFileSync(file, "utf8").replace(IMPORT, (_, href, layer) => {
    const css = inline(join(dirname(file), href));
    return layer ? `@layer ${layer}{${css}}` : css;
  });
}

// Drop comments (the first `/*! … */` banner stays) and collapse whitespace.
// Strings are copied through untouched.
function minify(css) {
  let out = "";
  let banner = "";
  let i = 0;
  while (i < css.length) {
    const c = css[i];
    if (c === '"' || c === "'") {
      let j = i + 1;
      while (j < css.length && css[j] !== c) j += css[j] === "\\" ? 2 : 1;
      out += css.slice(i, j + 1);
      i = j + 1;
    } else if (c === "/" && css[i + 1] === "*") {
      const end = css.indexOf("*/", i + 2) + 2;
      if (css[i + 2] === "!" && !banner) banner = css.slice(i, end) + "\n";
      out += " ";
      i = end;
    } else if (/\s/.test(c)) {
      out += " ";
      while (i < css.length && /\s/.test(css[i])) i++;
    } else {
      out += c;
      i++;
    }
  }
  return banner + out
    .replace(/ +/g, " ")
    .replace(/ ?([{};]) ?/g, "$1")
    .replace(/;}/g, "}")
    .trim() + "\n";
}

const bundled = inline(ENTRY);
if (/@import/.test(bundled)) {
  console.error("gen-bundle: an @import was not inlined; only `@import url(\"…\") [layer(…)];` is supported");
  process.exit(1);
}
writeFileSync(OUT, minify(bundled));
console.log(`wrote priv/static/gamut.min.css (${readFileSync(OUT).length} bytes)`);
