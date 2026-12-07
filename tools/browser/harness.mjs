// Shared setup for the browser tests: a static server for the built
// showcase (examples/showcase/dist), one headless Chromium, and a few
// helpers for reading focus.

import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { existsSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { extname, join, normalize, resolve } from "node:path";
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

// The browser: $CHROME_BIN, then a Chrome or Chromium on the PATH, then the
// one Playwright installs (`npx playwright-core install chromium`).
function chromePath() {
  if (process.env.CHROME_BIN) return process.env.CHROME_BIN;
  for (const name of ["google-chrome", "google-chrome-stable", "chromium", "chromium-browser"]) {
    try {
      return execFileSync("which", [name], { encoding: "utf8" }).trim();
    } catch {
      // not on the PATH: try the next name
    }
  }
  return undefined;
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
      ? join(SRC, normalize(path.slice(4)))
      : join(DIST, normalize(path === "/" ? "/index.html" : path));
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

  // A fresh context per page: no theme or brand left over in localStorage.
  async function open(hash = "", options = {}) {
    const context = await browser.newContext({
      viewport: options.viewport ?? { width: 1280, height: 800 },
      reducedMotion: options.reducedMotion ?? "reduce",
      colorScheme: options.colorScheme ?? "light",
    });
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
