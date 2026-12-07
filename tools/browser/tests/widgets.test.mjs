// Tabs, accordion, buttons in forms, and every component page loading.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { attr, focused, press, settle, start } from "../harness.mjs";

let app;
before(async () => (app = await start()));
after(() => app.stop());

test("tabs: arrows rove and wrap, Home/End, selection follows focus", async () => {
  const page = await app.open();
  const tabs = page.locator('button[id^="deploy-tab-"]');
  const count = await tabs.count();
  await tabs.first().focus();
  const selected = () => page.evaluate(() => document.activeElement.getAttribute("aria-selected"));
  await press(page, "ArrowRight");
  assert.equal(await tabs.nth(1).evaluate((el) => el === document.activeElement), true);
  assert.equal(await selected(), "true");
  await press(page, "End");
  assert.equal(await tabs.nth(count - 1).evaluate((el) => el === document.activeElement), true);
  await press(page, "ArrowRight");
  assert.equal(await tabs.first().evaluate((el) => el === document.activeElement), true);
  await press(page, "ArrowLeft", "Home");
  assert.equal(await tabs.first().evaluate((el) => el === document.activeElement), true);
  const panel = await page.evaluate(() => document.activeElement.getAttribute("aria-controls"));
  assert.ok(await page.evaluate((id) => document.getElementById(id) != null, panel));
});

test("accordion: Enter and Space toggle a panel", async () => {
  const page = await app.open();
  const header = page.locator("#faq-semantic-button").first();
  await header.focus();
  const before = await header.getAttribute("aria-expanded");
  await press(page, "Enter");
  assert.notEqual(await header.getAttribute("aria-expanded"), before);
  await press(page, " ");
  assert.equal(await header.getAttribute("aria-expanded"), before);
});

test("button: does not submit a form unless asked to", async () => {
  const page = await app.open();
  const types = await page.evaluate(() =>
    [...document.querySelectorAll("button.gamut-button")].map((b) => b.getAttribute("type")),
  );
  assert.ok(types.length > 10);
  assert.deepEqual(types.filter((type) => type == null), []);
});

test("field: validation waits for blur and the error replaces help", async () => {
  const page = await app.open();
  const email = page.locator("#email");
  await email.scrollIntoViewIfNeeded();
  await email.fill("ada");
  await settle(page);
  assert.equal(await page.locator("#email-error").count(), 0);
  assert.equal(await page.locator("#email-help").count(), 1);
  await page.locator("#notes").click();
  await settle(page);
  assert.equal(await page.locator("#email-error").count(), 1);
  assert.equal(await page.locator("#email-help").count(), 0);
  assert.equal(await email.getAttribute("aria-describedby"), "email-error");
  await email.fill("ada@example.com");
  await settle(page);
  assert.equal(await page.locator("#email-error").count(), 0);
  assert.equal(await page.locator("#email-help").count(), 1);
  assert.equal(await email.getAttribute("aria-describedby"), "email-help");
});

test("input and textarea pages: sizes and states are demonstrated", async () => {
  const page = await app.open("#/components/input");
  for (const id of ["input-sm", "input-md", "input-lg", "input-disabled", "input-readonly", "input-invalid"]) {
    assert.equal(await page.locator(`#${id}`).count(), 1, id);
  }
  assert.equal(await page.locator("#input-disabled").isDisabled(), true);
  assert.equal(await page.locator("#input-readonly").evaluate((el) => el.readOnly), true);
  assert.equal(await page.locator("#input-invalid").getAttribute("aria-invalid"), "true");
  await page.evaluate(() => (location.hash = "#/components/textarea"));
  await settle(page);
  for (const id of ["textarea-sm", "textarea-md", "textarea-lg", "textarea-disabled", "textarea-readonly"]) {
    assert.equal(await page.locator(`#${id}`).count(), 1, id);
  }
  assert.equal(await page.locator("#textarea-disabled").isDisabled(), true);
  assert.equal(await page.locator("#textarea-readonly").evaluate((el) => el.readOnly), true);
});

test("alert: the standard dismiss slot removes and restores the demo notice", async () => {
  const page = await app.open();
  const dismiss = page.getByRole("button", { name: "Dismiss contrast warning" });
  await dismiss.scrollIntoViewIfNeeded();
  await dismiss.click();
  await settle(page);
  assert.equal(await page.getByRole("button", { name: "Dismiss contrast warning" }).count(), 0);
  const restore = page.getByRole("button", { name: "Show it again" });
  assert.equal(await restore.count(), 1);
  await restore.click();
  await settle(page);
  assert.equal(await page.getByRole("button", { name: "Dismiss contrast warning" }).count(), 1);
});

test("theme: the choice is applied and survives a reload", async () => {
  const page = await app.open();
  await page.getByRole("button", { name: "Dark", exact: true }).first().click();
  await settle(page);
  assert.equal(await attr(page, "html", "data-theme"), "dark");
  await page.reload();
  await page.waitForSelector("#app > *");
  assert.equal(await attr(page, "html", "data-theme"), "dark");
});


test("copy failure is reported instead of shown as success", async () => {
  const page = await app.open();
  await page.evaluate(() => {
    Object.defineProperty(navigator, "clipboard", {
      configurable: true,
      value: { writeText: () => Promise.reject(new Error("denied")) },
    });
  });
  await page.locator(".code-copy").first().click();
  await page.waitForSelector(".gamut-toast--danger");
  const text = await page.locator(".gamut-toast--danger").first().textContent();
  assert.match(text, /Copy failed/);
});

test("overview: every id is unique", async () => {
  const page = await app.open();
  const duplicates = await page.evaluate(() => {
    const counts = new Map();
    for (const el of document.querySelectorAll("[id]")) counts.set(el.id, (counts.get(el.id) ?? 0) + 1);
    return [...counts].filter(([, count]) => count > 1).map(([id]) => id);
  });
  assert.deepEqual(duplicates, []);
});

test("guides: the recipes guide is linked from the showcase", async () => {
  const page = await app.open("#/guides");
  const link = page.getByRole("link", { name: /Recipes/ }).first();
  assert.match(await link.getAttribute("href"), /pages\/recipes\.md$/);
  assert.match(await link.textContent(), /copy-paste-ready wiring/);
});

test("initial load: the skip link is the first tab stop", async () => {
  const page = await app.open("#/guides");
  await press(page, "Tab");
  assert.equal(await focused(page), "a Skip to content");
});

test("component pages: every page renders without an error", async () => {
  const page = await app.open("#/components");
  const links = await page.evaluate(() =>
    [...new Set([...document.querySelectorAll('a[href^="#/components/"]')].map((a) => a.getAttribute("href")))],
  );
  assert.ok(links.length >= 40, `only ${links.length} component pages linked`);
  for (const link of links) {
    await page.evaluate((hash) => (location.hash = hash), link);
    await settle(page);
    assert.ok(await page.evaluate(() => document.querySelector("h1") != null), link);
  }
  assert.deepEqual(page.errors, []);
  assert.notEqual(await focused(page), null);
});
