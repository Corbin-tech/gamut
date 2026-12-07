// Tooltip, hover card, toast, date picker, light dismiss, resizable.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { attr, exists, focused, focusedId, press, settle, start } from "../harness.mjs";

let app;
before(async () => (app = await start()));
after(() => app.stop());

const style = (page, selector, property) =>
  page.evaluate(([s, p]) => getComputedStyle(document.querySelector(s))[p], [selector, property]);

test("tooltip: shows on focus, Escape hides it and keeps focus", async () => {
  const page = await app.open();
  const trigger = page.getByRole("button", { name: "Copy invoice number" });
  await trigger.focus();
  await page.waitForTimeout(150);
  assert.equal(await attr(page, "#copy-tip", "role"), "tooltip");
  assert.equal(await style(page, "#copy-tip", "opacity"), "1");
  await press(page, "Escape");
  await page.waitForTimeout(150);
  assert.equal(await focused(page), "button Copy invoice number");
  assert.equal(await style(page, "#copy-tip", "opacity"), "0");
  // It comes back the next time the trigger gets focus.
  await press(page, "Tab", "Shift+Tab");
  await page.waitForTimeout(150);
  assert.equal(await style(page, "#copy-tip", "opacity"), "1");
});

test("tooltip: a hidden bubble does not catch the pointer", async () => {
  const page = await app.open();
  await page.getByRole("button", { name: "Copy invoice number" }).scrollIntoViewIfNeeded();
  const box = await page.locator("#copy-tip").boundingBox();
  await page.mouse.move(box.x + box.width - 4, box.y + 4);
  await page.waitForTimeout(150);
  assert.equal(await style(page, "#copy-tip", "opacity"), "0");
});

test("hover card: exposed while shown, Escape hides it", async () => {
  const page = await app.open();
  const link = page.locator("#reviewer a, #reviewer button").first();
  await link.focus();
  await page.waitForTimeout(150);
  const card = "#reviewer .gamut-hover-card";
  assert.equal(await style(page, card, "visibility"), "visible");
  assert.notEqual(await attr(page, card, "aria-hidden"), "true");
  await press(page, "Escape");
  await page.waitForTimeout(150);
  assert.equal(await style(page, card, "visibility"), "hidden");
  assert.ok(await page.evaluate(() => document.querySelector("#reviewer").contains(document.activeElement)));
});

test("toast: the timer waits while the pointer or focus is on the region", async () => {
  const page = await app.open();
  await page.clock.install();
  await page.getByRole("button", { name: "Save draft" }).first().click();
  await settle(page);
  const toast = page.locator(".gamut-toast").first();
  await toast.hover();
  await page.clock.runFor(8000);
  await settle(page);
  assert.equal(await page.locator(".gamut-toast").count(), 1, "toast timed out under the pointer");
  await page.mouse.move(5, 5);
  // Focusing the dismiss button also holds the timer; blurring to body must resume it.
  await page.locator(".gamut-toast__dismiss").first().focus();
  await page.clock.runFor(8000);
  await settle(page);
  assert.equal(await page.locator(".gamut-toast").count(), 1, "toast timed out while focused");
  await page.evaluate(() => document.activeElement?.blur());
  await page.clock.runFor(7000);
  await settle(page);
  assert.equal(await page.locator(".gamut-toast").count(), 0, "toast stayed frozen after focusout to body");
});

test("toast: repeats collapse and keyboard dismissal hands focus to next toast then opener", async () => {
  const page = await app.open();
  const save = page.getByRole("button", { name: "Save draft" }).first();
  const fail = page.getByRole("button", { name: "Upload a large file" }).first();
  await save.click();
  await save.click();
  await settle(page);
  assert.equal(await page.locator(".gamut-toast").count(), 1);
  assert.match(await page.locator(".gamut-toast").first().textContent(), /Draft saved\. \(2\)/);
  assert.equal(await page.locator(".gamut-toast > .gamut-icon").count(), 1);
  await fail.click();
  await settle(page);
  assert.equal(await page.locator(".gamut-toast").count(), 2);
  await page.locator(".gamut-toast__dismiss").first().focus();
  await press(page, "Enter");
  assert.equal(await page.locator(".gamut-toast").count(), 1);
  assert.equal(await focused(page), "button Dismiss");
  await press(page, "Enter");
  assert.equal(await page.locator(".gamut-toast").count(), 0);
  assert.equal(await focused(page), "button Upload a large file");
});

test("date picker: grid keys, field description on trigger, Escape returns focus", async () => {
  const page = await app.open();
  assert.equal(await attr(page, "#due-trigger", "aria-describedby"), "due-help");
  await page.locator("#due-trigger").focus();
  await press(page, "Enter");
  assert.equal(await attr(page, "#due-trigger", "aria-expanded"), "true");
  const day = () => page.evaluate(() => document.activeElement.id);
  const start = await day();
  assert.match(start, /^due-day-/);
  await press(page, "ArrowRight");
  assert.notEqual(await day(), start);
  await press(page, "ArrowLeft");
  assert.equal(await day(), start);
  await press(page, "ArrowDown", "ArrowUp", "PageDown", "PageUp");
  assert.equal(await day(), start);
  await press(page, "Escape");
  assert.equal(await attr(page, "#due-trigger", "aria-expanded"), "false");
  assert.equal(await focusedId(page), "due-trigger");
});

test("date picker: focus leaving the popup closes it", async () => {
  const page = await app.open();
  await page.locator("#due-trigger").focus();
  await press(page, "Enter");
  for (let i = 0; i < 6; i++) await press(page, "Tab");
  const within = await page.evaluate(() => document.getElementById("due").contains(document.activeElement));
  assert.ok(within || (await attr(page, "#due-trigger", "aria-expanded")) === "false", "focus left an open calendar");
});

test("date picker: a press on another field closes it and keeps that focus", async () => {
  const page = await app.open();
  await page.locator("#due-trigger").click();
  await settle(page);
  assert.equal(await attr(page, "#due-trigger", "aria-expanded"), "true");
  await page.locator("#city").click();
  await settle(page);
  assert.equal(await attr(page, "#due-trigger", "aria-expanded"), "false");
  assert.equal(await focusedId(page), "city");
});

test("date picker: choosing a day closes and returns focus", async () => {
  const page = await app.open();
  await page.locator("#due-trigger").focus();
  await press(page, "Enter", "ArrowRight", "Enter");
  assert.equal(await attr(page, "#due-trigger", "aria-expanded"), "false");
  assert.equal(await focusedId(page), "due-trigger");
});

test("popover: Escape closes and returns focus to the trigger", async () => {
  const page = await app.open();
  const trigger = page.locator("#share-trigger");
  await trigger.scrollIntoViewIfNeeded();
  await trigger.focus();
  await press(page, "Enter");
  assert.equal(await trigger.getAttribute("aria-expanded"), "true");
  await press(page, "Tab");
  assert.equal(await page.locator("#share-url").evaluate((el) => el === document.activeElement), true);
  await press(page, "Escape");
  assert.equal(await trigger.getAttribute("aria-expanded"), "false");
  assert.equal(await focusedId(page), "share-trigger");
});

test("popover: a press right after opening still dismisses it", async () => {
  const page = await app.open();
  await page.locator("#share-trigger").scrollIntoViewIfNeeded();
  // Open and press outside in one task: no timer runs in between.
  const open = await page.evaluate(() => {
    document.getElementById("share-trigger").click();
    return new Promise((done) =>
      queueMicrotask(() => {
        document.body.dispatchEvent(new PointerEvent("pointerdown", { bubbles: true }));
        requestAnimationFrame(() => requestAnimationFrame(() =>
          done(document.getElementById("share-trigger").getAttribute("aria-expanded"))));
      }),
    );
  });
  assert.equal(open, "false");
});

test("resizable: arrows, Home and End move the separator", async () => {
  const page = await app.open();
  const handle = page.locator("#editor [role=separator]");
  await handle.focus();
  const now = () => handle.getAttribute("aria-valuenow");
  const start = Number(await now());
  await press(page, "ArrowRight");
  assert.ok(Number(await now()) > start);
  await press(page, "Home");
  assert.equal(await now(), await handle.getAttribute("aria-valuemin"));
  await press(page, "End");
  assert.equal(await now(), await handle.getAttribute("aria-valuemax"));
});

test("resizable: a drag ends when the button is released out of sight", async () => {
  const page = await app.open();
  const handle = page.locator("#editor [role=separator]");
  await handle.scrollIntoViewIfNeeded();
  const box = await handle.boundingBox();
  const y = box.y + box.height / 2;
  await page.mouse.move(box.x + box.width / 2, y);
  await page.mouse.down();
  await page.mouse.move(box.x + 60, y, { steps: 3 });
  await settle(page);
  const dragged = await handle.getAttribute("aria-valuenow");
  // The release happened where the page could not see it: the next move
  // arrives with no button held.
  await page.evaluate(([x, y]) => {
    document.dispatchEvent(new PointerEvent("pointermove", { bubbles: true, clientX: x, clientY: y, buttons: 0 }));
    document.dispatchEvent(new PointerEvent("pointermove", { bubbles: true, clientX: x, clientY: y, buttons: 0 }));
  }, [box.x - 80, y]);
  await settle(page);
  assert.equal(await handle.getAttribute("aria-valuenow"), dragged);
  await page.mouse.up();
});

test("resizable: right-click does not start a drag", async () => {
  const page = await app.open();
  const handle = page.locator("#editor [role=separator]");
  await handle.scrollIntoViewIfNeeded();
  const before = await handle.getAttribute("aria-valuenow");
  const box = await handle.boundingBox();
  const y = box.y + box.height / 2;
  await page.mouse.move(box.x + box.width / 2, y);
  await page.mouse.down({ button: "right" });
  await page.mouse.move(box.x + 80, y, { steps: 3 });
  await settle(page);
  assert.equal(await handle.getAttribute("aria-valuenow"), before);
  await page.mouse.up({ button: "right" });
});
