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

const motion_tokens = (page) =>
  page.evaluate(() => {
    const cs = getComputedStyle(document.documentElement);
    return {
      instant: cs.getPropertyValue("--gamut-motion-duration-instant").trim(),
      quick: cs.getPropertyValue("--gamut-motion-duration-quick").trim(),
      moderate: cs.getPropertyValue("--gamut-motion-duration-moderate").trim(),
      slow: cs.getPropertyValue("--gamut-motion-duration-slow").trim(),
    };
  });

const js_prefers_reduced = (page) =>
  page.evaluate(async () => {
    const ffi = await import("/ffi/motion.ffi.mjs");
    return ffi.prefersReducedMotion();
  });

async function icon_motion(page) {
  await page.getByRole("button", { name: "Animate", exact: true }).click();
  await settle(page);
  const cell = page.locator(".icon-cell:has(.gamut-icon--animated[data-motion])").first();
  await cell.scrollIntoViewIfNeeded();
  await cell.hover();
  return animation_name(cell.locator(".gamut-icon__move").first());
}

test("reduced motion: tokens collapse and infinite animations stop", async () => {
  const page = await app.open();
  assert.deepEqual(await motion_tokens(page), {
    instant: "0.01ms",
    quick: "0.01ms",
    moderate: "0.01ms",
    slow: "0.01ms",
  });
  assert.equal(await js_prefers_reduced(page), true);
  assert.equal(await animation_name(page.locator(".gamut-spinner").first()), "none");
  assert.equal(await animation_name(page.locator(".gamut-skeleton").first()), "none");
  assert.equal(await animation_name(page.locator(".gamut-progress--indeterminate .gamut-progress-fill")), "none");
  assert.equal(await animation_name(page.locator('.gamut-button[aria-busy="true"]').first(), "::before"), "none");
  assert.equal(await icon_motion(page), "none");
});

test("no motion preference: the same animations are available", async () => {
  const page = await app.open("", { reducedMotion: "no-preference" });
  assert.deepEqual(await motion_tokens(page), {
    instant: "50ms",
    quick: "120ms",
    moderate: "200ms",
    slow: "350ms",
  });
  assert.equal(await js_prefers_reduced(page), false);
  assert.equal(await animation_name(page.locator(".gamut-spinner").first()), "gamut-spinner-rotate");
  assert.equal(await animation_name(page.locator(".gamut-skeleton").first()), "gamut-skeleton-pulse");
  assert.equal(await animation_name(page.locator(".gamut-progress--indeterminate .gamut-progress-fill")), "gamut-progress-indeterminate");
  assert.equal(await animation_name(page.locator('.gamut-button[aria-busy="true"]').first(), "::before"), "gamut-button-busy");
  assert.notEqual(await icon_motion(page), "none");
});
