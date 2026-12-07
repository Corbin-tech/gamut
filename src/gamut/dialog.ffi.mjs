// gamut dialog FFI — focus trap + scroll lock (JS tier).
// Mirrors the motion FFI pattern: real behavior here, no-ops in
// gamut_dialog_ffi.erl — the server never traps focus or locks scroll.

// Modals nest (a command palette or alert dialog over a dialog), so
// traps are a stack and the scroll lock outlives the top one. Each trap
// remembers its own invoker; closing the top one hands the keyboard back to
// the one below.
const traps = []
let locked = false
let previous_overflow = ""

const focusable =
  'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])'

const targets = (panel) => Array.from(panel.querySelectorAll(focusable))

function listen(on) {
  const method = on ? "addEventListener" : "removeEventListener"
  document[method]("keydown", on_keydown, true)
  document[method]("focusin", on_focusin, true)
}

// The top live trap. A panel that left the DOM without a release (a close
// that raced its own open) is dropped rather than left holding the keyboard.
function top() {
  while (traps.length > 0 && !traps[traps.length - 1].panel.isConnected) {
    traps.pop()
    if (traps.length === 0) listen(false)
  }
  return traps[traps.length - 1]
}

function on_keydown(event) {
  if (event.key !== "Tab") return
  const trap = top()
  if (trap == null) return
  const items = targets(trap.panel)
  const index = items.indexOf(document.activeElement)
  // index is -1 when focus sits outside the panel (after an overlay click).
  if (items.length === 0 || (event.shiftKey && index <= 0)) {
    event.preventDefault()
    ;(items[items.length - 1] ?? trap.panel).focus()
  } else if (!event.shiftKey && (index === -1 || index === items.length - 1)) {
    event.preventDefault()
    ;(items[0] ?? trap.panel).focus()
  }
}

// Focus that lands outside the top panel (a click on the overlay followed
// by Tab, a script) is pulled back in.
function on_focusin(event) {
  const trap = top()
  if (trap == null || trap.panel.contains(event.target)) return
  ;(targets(trap.panel)[0] ?? trap.panel).focus()
}

export function trapFocus(selector) {
  const panel = document.querySelector(selector)
  if (panel == null) return
  const again = traps.findIndex((trap) => trap.panel === panel)
  const saved = again === -1 ? document.activeElement : traps[again].saved
  if (again !== -1) traps.splice(again, 1)
  if (traps.length === 0) listen(true)
  traps.push({ panel, saved })
  ;(targets(panel)[0] ?? panel).focus()
}

export function releaseFocus() {
  const trap = traps.pop()
  if (trap == null) return
  if (traps.length === 0) listen(false)
  if (trap.saved != null && trap.saved.isConnected) trap.saved.focus?.()
}

// The page stays locked for as long as any modal is trapped: `release`
// pops its trap first, so unlocking is a no-op while one remains below.
export function lockScroll() {
  if (locked) return
  locked = true
  previous_overflow = document.body.style.overflow
  document.body.style.overflow = "hidden"
}

export function unlockScroll() {
  if (!locked || top() != null) return
  locked = false
  document.body.style.overflow = previous_overflow
  previous_overflow = ""
}
