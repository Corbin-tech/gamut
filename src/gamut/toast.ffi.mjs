// gamut toast FFI — timers (JS tier). A no-op in gamut_toast_ffi.erl:
// server-rendered toasts do not time out.

export function setTimeout_(ms, callback) {
  globalThis.setTimeout(callback, ms)
}
