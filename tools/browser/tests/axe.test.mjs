// axe-core on the overview and on every component page, light and dark.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { settle, start } from "../harness.mjs";

const axe = createRequire(import.meta.url).resolve("axe-core/axe.min.js");

let app;
before(async () => (app = await start()));
after(() => app.stop());

async function violations(page) {
  const result = await page.evaluate(() =>
    window.axe.run(document, { runOnly: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa"] }),
  );
  return result.violations.map(
    (v) => `${v.id}: ${v.nodes.map((n) => n.target.join(" ")).slice(0, 3).join(" | ")}`,
  );
}

for (const scheme of ["light", "dark"]) {
  test(`axe: overview and component pages, ${scheme}`, async () => {
    const page = await app.open("", { colorScheme: scheme });
    await page.evaluate((mode) => (document.documentElement.dataset.theme = mode), scheme);
    // Let the colours of the new theme land before they are measured.
    await page.waitForTimeout(300);
    await page.addScriptTag({ path: axe });
    const found = [];
    for (const v of await violations(page)) found.push("overview " + v);
    await page.evaluate(() => (location.hash = "#/components"));
    await settle(page);
    const links = await page.evaluate(() =>
      [...new Set([...document.querySelectorAll('a[href^="#/components/"]')].map((a) => a.getAttribute("href")))],
    );
    for (const link of links) {
      await page.evaluate((hash) => (location.hash = hash), link);
      await settle(page);
      for (const v of await violations(page)) found.push(link + " " + v);
    }
    assert.deepEqual(found, []);
  });
}
