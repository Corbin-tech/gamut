// Reduced motion is a contract: finite transitions collapse through the
// duration tokens, infinite animations stop outright, and icon motion never
// starts. The no-preference pass keeps the contrast honest.
import { after, before, test } from "node:test";
import assert from "node:assert/strict";
import { settle, start } from "../harness.mjs";

let app;
before(async () => (app = await start()));
after(() => app.stop());

const animation_name = (locator, pseudo = null) =>
  locator.evaluate((el, pseudo) => getComputedStyle(el, pseudo).animationName, pseudo);

const motion_token = (page) =>
  page.evaluate(() => getComputedStyle(document.documentElement).getPropertyValue("--gamut-motion-duration-quick").trim());

async function icon_motion(page) {
  await page.getByRole("button", { name: "Animate", exact: true }).click();
  await settle(page);
  const cell = page.locator('button[title="Copy actions.copy([])"]');
  await cell.scrollIntoViewIfNeeded();
  await cell.hover();
  return animation_name(cell.locator(".gamut-icon__move"));
}

test("reduced motion: tokens collapse and infinite animations stop", async () => {
  const page = await app.open();
  assert.equal(await motion_token(page), "0.01ms");
  assert.equal(await animation_name(page.locator(".gamut-spinner").first()), "none");
  assert.equal(await animation_name(page.locator(".gamut-skeleton").first()), "none");
  assert.equal(await animation_name(page.locator(".gamut-progress--indeterminate .gamut-progress-fill")), "none");
  assert.equal(await animation_name(page.locator('.gamut-button[aria-busy="true"]').first(), "::before"), "none");
  assert.equal(await icon_motion(page), "none");
});

test("no motion preference: the same animations are available", async () => {
  const page = await app.open("", { reducedMotion: "no-preference" });
  assert.equal(await motion_token(page), "120ms");
  assert.equal(await animation_name(page.locator(".gamut-spinner").first()), "gamut-spinner-rotate");
  assert.equal(await animation_name(page.locator(".gamut-skeleton").first()), "gamut-skeleton-pulse");
  assert.equal(await animation_name(page.locator(".gamut-progress--indeterminate .gamut-progress-fill")), "gamut-progress-indeterminate");
  assert.equal(await animation_name(page.locator('.gamut-button[aria-busy="true"]').first(), "::before"), "gamut-button-busy");
  assert.notEqual(await icon_motion(page), "none");
});
