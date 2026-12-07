// APG Combobox (list autocomplete) and Select-Only Combobox.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { attr, exists, focusedId, press, settle, start } from "../harness.mjs";

let app;
before(async () => (app = await start()));
after(() => app.stop());

test("combobox: keys do nothing to a list that is not shown", async () => {
  const page = await app.open();
  await page.locator("#city").focus();
  await press(page, "ArrowDown", "Enter");
  assert.equal(await page.locator("#city").inputValue(), "");
});

test("combobox: type, arrow, Enter chooses; Escape closes then clears", async () => {
  const page = await app.open();
  const city = page.locator("#city");
  await city.focus();
  await page.keyboard.type("li");
  await settle(page);
  assert.equal(await attr(page, "#city", "aria-expanded"), "true");
  assert.equal(await attr(page, "#city", "aria-activedescendant"), null);
  await press(page, "ArrowDown");
  const active = await attr(page, "#city", "aria-activedescendant");
  assert.equal(await attr(page, "#" + active, "aria-selected"), "true");
  assert.equal(await page.locator(`#${active}.gamut-select__option--selected`).count(), 0);
  await press(page, "Enter");
  assert.equal(await attr(page, "#city", "aria-expanded"), "false");
  const chosen = await city.inputValue();
  assert.notEqual(chosen, "li");
  assert.equal(await focusedId(page), "city");
  // Reopening marks only the committed value with the selected check mark.
  await press(page, "ArrowDown");
  assert.equal(await page.locator("#city-listbox .gamut-select__option--selected .gamut-select__check").count(), 1);
  // Empty result after Escape + ArrowDown must never emit a dangling aria-activedescendant.
  await city.fill("zzz");
  await settle(page);
  await press(page, "Escape", "ArrowDown");
  assert.equal(await attr(page, "#city", "aria-activedescendant"), null);
  await page.keyboard.type("x");
  await press(page, "Escape");
  assert.equal(await attr(page, "#city", "aria-expanded"), "false");
  await press(page, "Escape");
  assert.equal(await city.inputValue(), "");
});

test("combobox: Tab closes the list and moves to the next control", async () => {
  const page = await app.open();
  await page.locator("#city").focus();
  await page.keyboard.type("a");
  await settle(page);
  assert.equal(await attr(page, "#city", "aria-expanded"), "true");
  await press(page, "Tab");
  assert.equal(await attr(page, "#city", "aria-expanded"), "false");
  assert.equal(await exists(page, "#city-listbox"), false);
  assert.notEqual(await focusedId(page), "city-listbox");
});

test("select: arrows, Home/End, Enter, Escape, Tab", async () => {
  const page = await app.open();
  const plan = page.locator("#plan");
  await plan.focus();
  await press(page, "ArrowDown");
  assert.equal(await attr(page, "#plan", "aria-expanded"), "true");
  assert.equal(await attr(page, "#plan-listbox", "aria-labelledby"), "plan-label");
  await press(page, "End");
  assert.equal(await attr(page, "#plan", "aria-activedescendant"), "plan-option-2");
  await press(page, "Home", "ArrowDown", "Enter");
  assert.equal(await attr(page, "#plan", "aria-expanded"), "false");
  assert.match(await plan.textContent(), /Studio/);
  assert.equal(await focusedId(page), "plan");
  await press(page, "Enter", "ArrowDown", "Escape");
  assert.match(await plan.textContent(), /Studio/);
  await press(page, " ", "ArrowDown", "Tab");
  assert.match(await plan.textContent(), /Agency/);
  assert.equal(await attr(page, "#plan", "aria-expanded"), "false");
});

test("select: typing a letter moves to the option that starts with it", async () => {
  const page = await app.open();
  const plan = page.locator("#plan");
  await plan.focus();
  await press(page, "Enter", "a");
  assert.equal(await attr(page, "#plan", "aria-activedescendant"), "plan-option-2");
  await press(page, "Escape");
  // Closed: Escape cleared the typeahead buffer, so typing immediately matches "s".
  await press(page, "s");
  assert.equal(await attr(page, "#plan", "aria-expanded"), "true");
  assert.equal(await attr(page, "#plan", "aria-activedescendant"), "plan-option-1");
  await press(page, "Enter");
  assert.match(await plan.textContent(), /Studio/);
});
