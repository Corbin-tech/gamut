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
import { dirname, join, posix, relative, resolve } from "node:path";

const ROOT = fileURLToPath(new URL("..", import.meta.url));
const ENTRY = join(ROOT, "priv/static/gamut.css");
const ENTRY_DIR = dirname(ENTRY);
const OUT = join(ROOT, "priv/static/gamut.min.css");

const IMPORT = /@import\s+url\("([^"]+)"\)(?:\s+layer\(([^)]+)\))?\s*;/g;

// Strip comments (preserving only the first `/*! ... */` banner when
// requested) without touching quoted strings. Fails on unclosed comments.
function stripComments(css, keepBanner) {
  let out = "";
  let banner = "";
  let i = 0;
  while (i < css.length) {
    const c = css[i];
    if (c === '"' || c === "'") {
      let j = i + 1;
      while (j < css.length && css[j] !== c) j += css[j] === "\\" ? 2 : 1;
      if (j >= css.length) throw new Error("gen-bundle: unclosed string literal");
      out += css.slice(i, j + 1);
      i = j + 1;
    } else if (c === "/" && css[i + 1] === "*") {
      const close = css.indexOf("*/", i + 2);
      if (close === -1) throw new Error("gen-bundle: unclosed CSS comment");
      const end = close + 2;
      if (keepBanner && css[i + 2] === "!" && !banner) {
        banner = css.slice(i, end) + "\n";
      }
      out += " ";
      i = end;
    } else {
      out += c;
      i++;
    }
  }
  return { banner, css: out };
}

// Rebase relative url(...) references when inlining a stylesheet from a
// subdirectory so every URL resolves relative to priv/static/gamut.min.css.
function rebaseUrls(css, fileDir) {
  if (fileDir === ENTRY_DIR) return css;
  return css.replace(/url\(\s*(['"]?)([^)'"]+)\1\s*\)/g, (match, quote, href) => {
    const trimmed = href.trim();
    if (/^(?:[a-z][a-z0-9+.-]*:|\/\/|\/|#)/i.test(trimmed)) return match;
    const abs = resolve(fileDir, trimmed);
    const rel = relative(ENTRY_DIR, abs).split("\\").join("/");
    const normalized = rel.startsWith(".") ? rel : `./${rel}`;
    return `url(${quote}${posix.normalize(normalized).replace(/^(?!\.?\.\/)/, "./")}${quote})`;
  });
}

function inline(file, isRoot = false) {
  const raw = readFileSync(file, "utf8");
  const { banner, css } = stripComments(raw, isRoot);
  const fileDir = dirname(file);
  const inlined = css.replace(IMPORT, (_, href, layer) => {
    const child = inline(join(fileDir, href), false);
    const rebased = rebaseUrls(child.css, dirname(join(fileDir, href)));
    return layer ? `@layer ${layer}{${rebased}}` : rebased;
  });
  return { banner, css: inlined };
}

// Minify whitespace and punctuation outside quoted strings in a single pass.
function minify(css) {
  let out = "";
  let i = 0;
  let pendingSpace = false;
  while (i < css.length) {
    const c = css[i];
    if (c === '"' || c === "'") {
      if (pendingSpace && out.length > 0 && !/[{;]$/.test(out)) out += " ";
      pendingSpace = false;
      let j = i + 1;
      while (j < css.length && css[j] !== c) j += css[j] === "\\" ? 2 : 1;
      if (j >= css.length) throw new Error("gen-bundle: unclosed string literal");
      out += css.slice(i, j + 1);
      i = j + 1;
    } else if (/\s/.test(c)) {
      pendingSpace = true;
      while (i < css.length && /\s/.test(css[i])) i++;
    } else if (c === "{" || c === ";" || c === "}") {
      pendingSpace = false;
      if (c === "}" && out.endsWith(";")) out = out.slice(0, -1);
      out += c;
      i++;
    } else {
      if (pendingSpace && out.length > 0 && !/[{};]$/.test(out)) out += " ";
      pendingSpace = false;
      out += c;
      i++;
    }
  }
  return out.trim() + "\n";
}

const { banner, css: bundled } = inline(ENTRY, true);
if (/@import\b/.test(bundled)) {
  console.error("gen-bundle: an @import was not inlined; only `@import url(\"…\") [layer(…)];` is supported");
  process.exit(1);
}
writeFileSync(OUT, banner + minify(bundled));
console.log(`wrote priv/static/gamut.min.css (${readFileSync(OUT).length} bytes)`);
