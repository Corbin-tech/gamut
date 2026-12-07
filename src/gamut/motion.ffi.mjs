// gamut motion FFI — the self-terminating rAF clock (JS tier).
// Exactly one frame is requested per `clock` call; the loop lives in the
// Gleam update function, so the clock starves when the animation list is
// empty. No timers, no idle frames.

export function requestFrame(callback) {
  if (typeof requestAnimationFrame === "function") requestAnimationFrame(callback)
}

export function prefersReducedMotion() {
  return globalThis.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false
}
