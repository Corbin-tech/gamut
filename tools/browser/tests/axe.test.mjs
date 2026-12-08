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

test("axe: open overlays and visible toasts pass WCAG 2.2 AA", async () => {
  const page = await app.open();
  await page.addScriptTag({ path: axe });
  const found = [];
  const check = async (name) => {
    for (const v of await violations(page)) found.push(`${name}: ${v}`);
  };

  // Open combobox listbox
  await page.locator("#city").focus();
  await page.keyboard.type("li");
  await settle(page);
  await check("combobox-open");
  await page.keyboard.press("Escape");
  await settle(page);

  // Open select listbox
  await page.locator("#plan").click();
  await settle(page);
  await check("select-open");
  await page.keyboard.press("Escape");
  await settle(page);

  // Open date picker calendar
  await page.locator("#due-trigger").click();
  await settle(page);
  await check("date-picker-open");
  await page.keyboard.press("Escape");
  await settle(page);

  // Scroll the Overlays section into view the same way section navigation does
  // so earlier sections are cleanly off-screen rather than straddling the
  // sticky header during the axe scan.
  await page.evaluate(() => document.getElementById("overlays")?.scrollIntoView({ block: "start" }));
  await settle(page);

  // Open popover
  await page.locator("#share-trigger").click();
  await settle(page);
  await check("popover-open");
  await page.keyboard.press("Escape");
  await settle(page);

  // Open dropdown menu
  await page.locator("#row-actions-trigger").click();
  await settle(page);
  await check("dropdown-menu-open");
  await page.keyboard.press("Escape");
  await settle(page);

  // Open navigation menu panel
  await page.locator("#docs-nav-guides-trigger").click();
  await settle(page);
  await check("nav-menu-open");
  await page.keyboard.press("Escape");
  await settle(page);

  // Trigger a visible toast
  await page.getByRole("button", { name: "Save draft" }).first().click();
  await settle(page);
  await check("toast-visible");

  // Open modal dialog
  await page.getByRole("button", { name: "Open dialog", exact: true }).first().click();
  await page.waitForSelector("#draft");
  await check("dialog-open");
  await page.keyboard.press("Escape");
  await settle(page);

  // Open command palette
  await page.getByRole("button", { name: "Open the palette", exact: true }).first().click();
  await page.waitForSelector("#palette");
  await check("command-palette-open");
  await page.keyboard.press("Escape");
  await settle(page);

  assert.deepEqual(found, []);
});

test("forced-colors: active options and solid buttons keep system-color contrast", async () => {
  const page = await app.open("", { forcedColors: "active" });
  // Open combobox and highlight an option: active option must paint Highlight/HighlightText.
  await page.locator("#city").focus();
  await page.keyboard.type("li");
  await settle(page);
  await page.keyboard.press("ArrowDown");
  await settle(page);
  const comboActive = await page.locator("#city-listbox .gamut-select__option--active").evaluate((el) => {
    const cs = getComputedStyle(el);
    return { bg: cs.backgroundColor, color: cs.color };
  });
  assert.notEqual(comboActive.bg, comboActive.color, "active combobox option has invisible text in forced-colors");

  // Verify solid button keeps distinct background & text on hover in forced-colors.
  const btn = page.locator(".gamut-button--solid").first();
  await btn.hover();
  const btnStyle = await btn.evaluate((el) => {
    const cs = getComputedStyle(el);
    return { bg: cs.backgroundColor, color: cs.color };
  });
  assert.notEqual(btnStyle.bg, btnStyle.color, "solid button lost contrast on hover in forced-colors");
});
