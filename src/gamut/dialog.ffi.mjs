// gamut dialog FFI — focus trap + scroll lock (JS tier).
// Mirrors the motion FFI pattern: real behavior here, no-ops in
// gamut_dialog_ffi.erl — the server never traps focus or locks scroll.

let cleanup = null
let saved = null
let locked = false
let previous_overflow = ""

const focusable =
  'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])'

export function trapFocus(selector) {
  const panel = document.querySelector(selector)
  if (panel == null) return
  if (cleanup != null) {
    // Swapping dialogs: drop the old listener but keep focus where it is.
    cleanup()
    cleanup = null
  }
  saved = document.activeElement
  const targets = () => Array.from(panel.querySelectorAll(focusable))
  ;(targets()[0] ?? panel).focus()
  const on_keydown = (event) => {
    if (event.key !== "Tab") return
    const items = targets()
    const index = items.indexOf(document.activeElement)
    if (items.length === 0 || (event.shiftKey && index <= 0)) {
      event.preventDefault()
      ;(items[items.length - 1] ?? panel).focus()
    } else if (!event.shiftKey && index === items.length - 1) {
      event.preventDefault()
      ;(items[0] ?? panel).focus()
    }
  }
  panel.addEventListener("keydown", on_keydown)
  cleanup = () => panel.removeEventListener("keydown", on_keydown)
}

export function releaseFocus() {
  if (cleanup != null) {
    cleanup()
    cleanup = null
  }
  if (saved != null) {
    saved.focus?.()
    saved = null
  }
}

export function lockScroll() {
  if (locked) return
  locked = true
  previous_overflow = document.body.style.overflow
  document.body.style.overflow = "hidden"
}

export function unlockScroll() {
  if (!locked) return
  locked = false
  document.body.style.overflow = previous_overflow
  previous_overflow = ""
}
