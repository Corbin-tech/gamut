// Keyboard contracts for native form controls, toggles, disclosures,
// navigation, tables, sliders, scroll regions, and the sidebar.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { attr, focusedId, press, start } from "../harness.mjs";

let app;
before(async () => (app = await start()));
after(() => app.stop());

test("checkbox and switch: Space toggles the native control", async () => {
  const page = await app.open();
  const checkbox = page.locator('input[name="receipt"]');
  await checkbox.focus();
  assert.equal(await checkbox.isChecked(), true);
  await press(page, " ");
  assert.equal(await checkbox.isChecked(), false);
  await press(page, " ");
  assert.equal(await checkbox.isChecked(), true);

  const switchControl = page.locator('input[name="autoplay"]');
  await switchControl.focus();
  assert.equal(await switchControl.isChecked(), false);
  assert.equal(await switchControl.getAttribute("role"), "switch");
  await press(page, " ");
  assert.equal(await switchControl.isChecked(), true);
  await press(page, " ");
  assert.equal(await switchControl.isChecked(), false);
  assert.deepEqual(page.errors, []);
});

test("radio group: arrow keys move selection and focus together", async () => {
  const page = await app.open();
  const standard = page.locator('input[name="speed"][value="standard"]');
  const express = page.locator('input[name="speed"][value="express"]');
  await standard.focus();
  assert.equal(await standard.isChecked(), true);
  await press(page, "ArrowDown");
  assert.equal(await express.isChecked(), true);
  assert.equal(await page.evaluate(() => document.activeElement.value), "express");
  await press(page, "ArrowUp");
  assert.equal(await standard.isChecked(), true);
  assert.equal(await page.evaluate(() => document.activeElement.value), "standard");
});

test("toggle and toggle group: Enter and Space update aria-pressed", async () => {
  const page = await app.open();
  const italic = page.getByRole("button", { name: "Italic" }).first();
  await italic.focus();
  assert.equal(await italic.getAttribute("aria-pressed"), "false");
  await press(page, "Enter");
  assert.equal(await italic.getAttribute("aria-pressed"), "true");
  await press(page, " ");
  assert.equal(await italic.getAttribute("aria-pressed"), "false");

  const labels = page.getByRole("button", { name: "Labels" }).first();
  await labels.focus();
  assert.equal(await labels.getAttribute("aria-pressed"), "false");
  await press(page, " ");
  assert.equal(await labels.getAttribute("aria-pressed"), "true");
});

test("navigation menu: disclosure opens, Escape closes and returns focus", async () => {
  const page = await app.open();
  const trigger = page.locator("#docs-nav-guides-trigger");
  await trigger.scrollIntoViewIfNeeded();
  await trigger.focus();
  await press(page, "Enter");
  assert.equal(await trigger.getAttribute("aria-expanded"), "true");
  assert.equal(await page.locator("#docs-nav-guides-panel").count(), 1);
  await press(page, "Tab");
  assert.equal(
    await page.locator("#docs-nav-guides-panel a").first().evaluate((el) => el === document.activeElement),
    true,
  );
  await press(page, "Escape");
  assert.equal(await trigger.getAttribute("aria-expanded"), "false");
  assert.equal(await page.locator("#docs-nav-guides-panel").count(), 0);
  assert.equal(await focusedId(page), "docs-nav-guides-trigger");
});

test("sidebar: the toggle keeps aria-expanded in sync", async () => {
  const page = await app.open();
  const toggle = page.locator('[aria-controls="project-sidebar"]').first();
  await toggle.scrollIntoViewIfNeeded();
  await toggle.focus();
  assert.equal(await attr(page, '[aria-controls="project-sidebar"]', "aria-expanded"), "true");
  await press(page, "Enter");
  assert.equal(await attr(page, '[aria-controls="project-sidebar"]', "aria-expanded"), "false");
  assert.equal(await page.locator("#project-sidebar").evaluate((el) => el.hidden), true);
  await press(page, "Enter");
  assert.equal(await attr(page, '[aria-controls="project-sidebar"]', "aria-expanded"), "true");
  assert.equal(await page.locator("#project-sidebar").evaluate((el) => el.hidden), false);
});

test("collapsible: Enter and Space toggle the disclosure", async () => {
  const page = await app.open();
  const trigger = page.locator("#release-notes-button");
  await trigger.scrollIntoViewIfNeeded();
  await trigger.focus();
  assert.equal(await trigger.getAttribute("aria-expanded"), "false");
  await press(page, "Enter");
  assert.equal(await trigger.getAttribute("aria-expanded"), "true");
  await press(page, " ");
  assert.equal(await trigger.getAttribute("aria-expanded"), "false");
});

test("slider: arrows step and Home/End jump to the limits", async () => {
  const page = await app.open();
  const slider = page.locator("#volume");
  await slider.scrollIntoViewIfNeeded();
  await slider.focus();
  assert.equal(await slider.inputValue(), "60");
  await press(page, "ArrowRight");
  assert.equal(await slider.inputValue(), "65");
  await press(page, "Home");
  assert.equal(await slider.inputValue(), "0");
  await press(page, "End");
  assert.equal(await slider.inputValue(), "100");
});

test("table: keyboard activation sorts the sortable column", async () => {
  const page = await app.open();
  const header = page.locator("#invoices th").first();
  const button = header.locator("button");
  await button.scrollIntoViewIfNeeded();
  await button.focus();
  assert.equal(await header.getAttribute("aria-sort"), "ascending");
  await press(page, "Enter");
  assert.equal(await header.getAttribute("aria-sort"), "descending");
});

test("scroll area: the named region scrolls from the keyboard", async () => {
  const page = await app.open();
  const region = page.getByRole("region", { name: "Release notes" });
  await region.scrollIntoViewIfNeeded();
  await region.focus();
  assert.equal(await region.evaluate((el) => el.scrollTop), 0);
  await press(page, "ArrowDown");
  assert.ok((await region.evaluate((el) => el.scrollTop)) > 0);
});
