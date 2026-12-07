// APG Menu Button and the context menu built on it.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { attr, exists, focused, focusedId, press, settle, start } from "../harness.mjs";

let app;
before(async () => (app = await start()));
after(() => app.stop());

const menuButton = (page) => page.locator("#row-actions-trigger");

test("dropdown menu: open, rove, Home/End, Escape returns focus", async () => {
  const page = await app.open();
  await menuButton(page).focus();
  await press(page, "ArrowDown");
  assert.equal(await attr(page, "#row-actions-trigger", "aria-expanded"), "true");
  assert.equal(await focusedId(page), "row-actions-item-0");
  await press(page, "ArrowDown");
  assert.equal(await focusedId(page), "row-actions-item-1");
  await press(page, "End");
  assert.equal(await focusedId(page), "row-actions-item-2");
  await press(page, "ArrowDown");
  assert.equal(await focusedId(page), "row-actions-item-0");
  await press(page, "Home", "ArrowUp");
  assert.equal(await focusedId(page), "row-actions-item-2");
  await press(page, "Escape");
  assert.equal(await exists(page, "#row-actions-menu"), false);
  assert.equal(await focusedId(page), "row-actions-trigger");
});

test("dropdown menu: Enter activates an item; a press outside closes", async () => {
  const page = await app.open();
  await menuButton(page).focus();
  await press(page, "Enter", "ArrowDown", "Enter");
  assert.equal(await exists(page, "#row-actions-menu"), false);
  assert.match(await page.locator("#overlays").textContent(), /Last action: Duplicate/);
  await menuButton(page).click();
  await settle(page);
  assert.ok(await exists(page, "#row-actions-menu"));
  await page.mouse.click(5, 300);
  await settle(page);
  assert.equal(await exists(page, "#row-actions-menu"), false);
});

test("dropdown menu: a letter moves to the item that starts with it", async () => {
  const page = await app.open();
  await menuButton(page).focus();
  await press(page, "Enter", "a");
  assert.equal(await focused(page), "button#row-actions-item-2 Archive");
  await page.waitForTimeout(600);
  await press(page, "d");
  assert.equal(await focused(page), "button#row-actions-item-1 Duplicate");
});

test("context menu: keyboard open, typeahead, Escape", async () => {
  const page = await app.open();
  await page.locator("#file-trigger").focus();
  await press(page, "Shift+F10");
  if (!(await exists(page, "#file-menu"))) await press(page, "ContextMenu");
  assert.ok(await exists(page, "#file-menu"));
  assert.equal(await focusedId(page), "file-item-0");
  const second = await page.locator("#file-item-1").textContent();
  await press(page, second.trim()[0].toLowerCase());
  const first = await page.locator("#file-item-0").textContent();
  if (first.trim()[0] !== second.trim()[0]) assert.equal(await focusedId(page), "file-item-1");
  await press(page, "Escape");
  assert.equal(await exists(page, "#file-menu"), false);
  assert.equal(await focusedId(page), "file-trigger");
});

test("context menu: stays inside a narrow viewport", async () => {
  const page = await app.open("", { viewport: { width: 420, height: 700 } });
  const target = page.locator("#file-trigger");
  await target.scrollIntoViewIfNeeded();
  const box = await target.boundingBox();
  await page.mouse.click(box.x + box.width - 6, box.y + box.height / 2, { button: "right" });
  await page.waitForSelector("#file-menu");
  const menu = await page.locator("#file-menu").boundingBox();
  const width = await page.evaluate(() => document.documentElement.clientWidth);
  assert.ok(menu.x >= 0 && menu.x + menu.width <= width, `menu spans ${menu.x}..${menu.x + menu.width} of ${width}`);
});

test("context menu: opens at the pointer when there is room", async () => {
  const page = await app.open();
  const target = page.locator("#file-trigger");
  await target.scrollIntoViewIfNeeded();
  const box = await target.boundingBox();
  await page.mouse.click(box.x + 20, box.y + 10, { button: "right" });
  await page.waitForSelector("#file-menu");
  const menu = await page.locator("#file-menu").boundingBox();
  assert.ok(Math.abs(menu.x - (box.x + 20)) <= 1 && Math.abs(menu.y - (box.y + 10)) <= 1);
  await page.locator("#file-item-1").click();
  await settle(page);
  assert.equal(await exists(page, "#file-menu"), false);
});
