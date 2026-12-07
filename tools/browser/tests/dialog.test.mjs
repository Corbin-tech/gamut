// APG Dialog (Modal): focus moves in, Tab cycles inside, Escape closes,
// focus returns to the invoker; modals nest; the page does not scroll or
// shift while one is open.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { attr, exists, focused, press, settle, start } from "../harness.mjs";

let app;
before(async () => (app = await start()));
after(() => app.stop());

const trigger = (page, name) => page.getByRole("button", { name, exact: true }).first();
const inside = (page, id) =>
  page.evaluate((id) => document.getElementById(id)?.contains(document.activeElement) ?? false, id);

async function openDialog(page) {
  await trigger(page, "Open dialog").focus();
  await press(page, "Enter");
  await page.waitForSelector("#draft");
}

test("dialog: focus moves in, Tab cycles, Escape returns focus", async () => {
  const page = await app.open();
  await openDialog(page);
  assert.equal(await attr(page, "#draft", "aria-modal"), "true");
  assert.ok(await inside(page, "draft"));
  for (let i = 0; i < 6; i++) {
    await press(page, "Tab");
    assert.ok(await inside(page, "draft"), `Tab ${i + 1} left the dialog`);
  }
  await press(page, "Shift+Tab", "Shift+Tab", "Shift+Tab", "Shift+Tab");
  assert.ok(await inside(page, "draft"));
  await press(page, "Escape");
  assert.equal(await exists(page, "#draft"), false);
  assert.equal(await focused(page), "button Open dialog");
  assert.deepEqual(page.errors, []);
});

test("dialog: a press on the overlay does not let the keyboard out", async () => {
  const page = await app.open();
  await openDialog(page);
  await page.mouse.click(5, 5);
  await settle(page);
  if (await exists(page, "#draft")) {
    await press(page, "Shift+Tab");
    assert.ok(await inside(page, "draft"), "Shift+Tab after an overlay press left the dialog");
    await page.mouse.click(5, 5);
    await press(page, "Escape");
    assert.equal(await exists(page, "#draft"), false, "Escape after an overlay press did not close");
  }
  assert.equal(await focused(page), "button Open dialog");
});

test("dialog: a nested modal keeps the scroll lock and each invoker", async () => {
  const page = await app.open();
  await openDialog(page);
  await press(page, "Control+k");
  await page.waitForSelector("#palette");
  assert.ok(await inside(page, "palette"));
  await press(page, "Escape");
  assert.equal(await exists(page, "#palette"), false);
  assert.ok(await exists(page, "#draft"));
  assert.ok(await inside(page, "draft"), "focus did not return to the dialog below");
  assert.equal(await page.evaluate(() => document.body.style.overflow), "hidden");
  await press(page, "Escape");
  assert.equal(await focused(page), "button Open dialog");
  assert.equal(await page.evaluate(() => document.body.style.overflow), "");
});

test("dialog: locking the scroll does not shift the page", async () => {
  const page = await app.open();
  const edge = () => page.evaluate(() => document.querySelector("#app").getBoundingClientRect().right);
  const before = await edge();
  const scrollbar = await page.evaluate(() => window.innerWidth - document.documentElement.clientWidth);
  if (process.platform !== "darwin") {
    assert.ok(scrollbar > 0, "the page has no classic scrollbar to lose");
  }
  await openDialog(page);
  assert.equal(await edge(), before, "content moved when the scroll locked");
  await press(page, "Escape");
  assert.equal(await edge(), before);
  assert.equal(await page.evaluate(() => document.body.style.paddingRight), "");
});

test("alert dialog and sheet: Escape returns focus to the invoker", async () => {
  const page = await app.open();
  for (const [name, id] of [["Open alert dialog", "delete-key"], ["Open sheet", "filters"]]) {
    await trigger(page, name).focus();
    await press(page, "Enter");
    await page.waitForSelector("#" + id);
    assert.ok(await inside(page, id));
    await press(page, "Tab", "Escape");
    assert.equal(await exists(page, "#" + id), false);
    assert.equal(await focused(page), "button " + name);
  }
});

test("command palette: Escape returns focus to the invoking control", async () => {
  const page = await app.open();
  await trigger(page, "Open the palette").focus();
  await press(page, "Enter");
  await page.waitForSelector("#palette");
  assert.ok(await inside(page, "palette"));
  await press(page, "Escape");
  assert.equal(await exists(page, "#palette"), false);
  assert.equal(await focused(page), "button Open the palette");
});

test("command palette: arrows move the active command, no results collapses", async () => {
  const page = await app.open();
  await trigger(page, "Open the palette").focus();
  await press(page, "Enter");
  await page.waitForSelector("#palette");
  assert.equal(await page.locator("#palette .gamut-command-palette__search-icon").count(), 1);
  assert.equal(await page.locator("#palette .gamut-command-palette__footer").count(), 1);
  const input = "#palette input";
  assert.equal(await attr(page, input, "aria-expanded"), "true");
  const first = await attr(page, input, "aria-activedescendant");
  await press(page, "ArrowDown");
  assert.notEqual(await attr(page, input, "aria-activedescendant"), first);
  await page.keyboard.type("zzzq");
  await settle(page);
  assert.equal(await attr(page, input, "aria-expanded"), "false");
  assert.equal(await attr(page, input, "aria-activedescendant"), null);
  await page.locator(input).fill("Dark");
  await settle(page);
  await press(page, "Enter");
  assert.equal(await exists(page, "#palette"), false);
  assert.equal(await focused(page), "button Open the palette");
});

test("dialog: hidden/disabled targets are skipped, numeric IDs work, and unmounted modals unlock scroll", async () => {
  const page = await app.open();
  const result = await page.evaluate(async () => {
    const ffi = await import("/ffi/dialog.ffi.mjs");
    document.body.insertAdjacentHTML(
      "beforeend",
      `<div id="42-modal">
         <input type="hidden" id="m-hidden" />
         <fieldset disabled><button id="m-fieldset-dis">disabled</button></fieldset>
         <button id="m-first">first</button>
         <button id="m-last">last</button>
         <button id="m-vis-hidden" style="visibility:hidden">invisible</button>
       </div>`,
    );
    ffi.lockScroll();
    ffi.trapFocus("#42-modal");
    const firstFocused = document.activeElement?.id;
    // Remove modal without calling releaseFocus: pruning should unlock scroll.
    document.getElementById("42-modal").remove();
    document.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true }));
    return { firstFocused, overflowAfterUnmount: document.body.style.overflow };
  });
  assert.deepEqual(result, { firstFocused: "m-first", overflowAfterUnmount: "" });
});

test("dialog: releasing a modal below the top one keeps focus and the invoker", async () => {
  const page = await app.open();
  const result = await page.evaluate(async () => {
    const ffi = await import("/ffi/dialog.ffi.mjs");
    document.body.insertAdjacentHTML(
      "beforeend",
      `<button id="t-invoker">open</button>
       <div id="t-below"><button id="t-below-button">below</button></div>
       <div id="t-above"><button id="t-above-button">above</button></div>`,
    );
    document.getElementById("t-invoker").focus();
    ffi.lockScroll();
    ffi.trapFocus("#t-below");
    ffi.trapFocus("#t-above");
    // The lower modal closes first.
    ffi.releaseFocus("#t-below");
    ffi.unlockScroll();
    const afterBelow = [document.activeElement.id, document.body.style.overflow];
    ffi.releaseFocus("#t-above");
    ffi.unlockScroll();
    return [afterBelow, [document.activeElement.id, document.body.style.overflow]];
  });
  assert.deepEqual(result, [
    ["t-above-button", "hidden"],
    ["t-invoker", ""],
  ]);
});
