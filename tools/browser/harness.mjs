// Shared setup for the browser tests: a static server for the built
// showcase (examples/showcase/dist), one headless Chromium, and a few
// helpers for reading focus.

import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { existsSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { extname, join, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { chromium } from "playwright-core";

const DIST = resolve(fileURLToPath(new URL("../../examples/showcase/dist", import.meta.url)));

const SRC = resolve(fileURLToPath(new URL("../../src/gamut", import.meta.url)));

const TYPES = {
  ".mjs": "text/javascript",
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript",
  ".css": "text/css",
  ".svg": "image/svg+xml",
  ".woff2": "font/woff2",
};

// The browser: $CHROME_BIN, then a Chrome or Chromium on the PATH (or macOS
// Google Chrome.app), then Playwright's own installed Chromium.
function chromePath() {
  if (process.env.CHROME_BIN) return process.env.CHROME_BIN;
  for (const name of ["google-chrome", "google-chrome-stable", "chromium", "chromium-browser"]) {
    try {
      return execFileSync("which", [name], { encoding: "utf8" }).trim();
    } catch {
      // not on the PATH: try the next name
    }
  }
  const macChrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
  if (existsSync(macChrome)) return macChrome;
  return undefined;
}

function safeResolve(base, relPath) {
  const candidate = resolve(base, relPath.replace(/^\/+/, ""));
  if (candidate !== base && !candidate.startsWith(base + sep)) return null;
  return candidate;
}

export async function start() {
  if (!existsSync(join(DIST, "index.html"))) {
    throw new Error("examples/showcase/dist is missing: run examples/showcase/build.sh first");
  }
  const server = createServer(async (request, response) => {
    const path = decodeURIComponent(new URL(request.url, "http://localhost").pathname);
    // /ffi/<name>.ffi.mjs serves the library's own FFI module, so a test
    // can call it directly for cases the showcase has no demo of.
    const file = path.startsWith("/ffi/")
      ? safeResolve(SRC, path.slice(5))
      : safeResolve(DIST, path === "/" ? "index.html" : path);
    if (file == null) {
      response.writeHead(403).end();
      return;
    }
    try {
      const body = await readFile(file);
      response.writeHead(200, { "content-type": TYPES[extname(file)] ?? "application/octet-stream" });
      response.end(body);
    } catch {
      response.writeHead(404).end();
    }
  });
  await new Promise((done) => server.listen(0, "127.0.0.1", done));
  const url = `http://127.0.0.1:${server.address().port}/`;
  const browser = await chromium.launch({
    executablePath: chromePath(),
    args: ["--no-sandbox"],
    // Keep real scrollbars: the scroll lock is tested against their width.
    ignoreDefaultArgs: ["--hide-scrollbars"],
  });
  const contexts = [];

  // A fresh context per page: no theme or brand left over in localStorage.
  async function open(hash = "", options = {}) {
    const context = await browser.newContext({
      viewport: options.viewport ?? { width: 1280, height: 800 },
      reducedMotion: options.reducedMotion ?? "reduce",
      colorScheme: options.colorScheme ?? "light",
      forcedColors: options.forcedColors ?? "none",
    });
    contexts.push(context);
    const page = await context.newPage();
    const errors = [];
    page.on("pageerror", (error) => errors.push(error.message));
    page.on("console", (message) => {
      if (message.type() === "error") errors.push(message.text());
    });
    await page.goto(url + hash);
    await page.waitForSelector("#app > *");
    page.errors = errors;
    return page;
  }

  async function stop() {
    for (const context of contexts) {
      await context.close().catch(() => {});
    }
    await browser.close();
    await new Promise((done) => server.close(done));
  }

  return { open, stop, url };
}

// Lustre renders on the next animation frame: wait for two.
export const settle = (page) =>
  page.evaluate(
    () => new Promise((done) => requestAnimationFrame(() => requestAnimationFrame(() => done()))),
  );

export async function press(page, ...keys) {
  for (const key of keys) {
    await page.keyboard.press(key);
    await settle(page);
  }
}

// What has focus, as "tag#id" plus its accessible text.
export const focused = (page) =>
  page.evaluate(() => {
    const el = document.activeElement;
    if (el == null || el === document.body) return "body";
    const name = el.getAttribute("aria-label") ?? el.textContent.trim().slice(0, 40);
    return `${el.tagName.toLowerCase()}${el.id ? "#" + el.id : ""} ${name}`.trim();
  });

export const focusedId = (page) => page.evaluate(() => document.activeElement?.id ?? "");

export const attr = (page, selector, name) =>
  page.evaluate(([s, n]) => document.querySelector(s)?.getAttribute(n) ?? null, [selector, name]);

export const exists = (page, selector) =>
  page.evaluate((s) => document.querySelector(s) != null, selector);
