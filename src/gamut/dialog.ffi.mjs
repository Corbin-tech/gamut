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
let previous_padding = ""

const focusable =
  'a[href], button:not([disabled]), input:not([disabled]):not([type="hidden"]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])'

const targets = (panel) =>
  Array.from(panel.querySelectorAll(focusable)).filter((el) => {
    if (el.closest("[hidden], [inert], fieldset:disabled")) return false
    if (el.getClientRects().length === 0) return false
    return getComputedStyle(el).visibility !== "hidden"
  })

function findPanel(selector) {
  if (selector.startsWith("#")) {
    const byId = document.getElementById(selector.slice(1))
    if (byId != null) return byId
  }
  try {
    return document.querySelector(selector)
  } catch {
    return null
  }
}

function listen(on) {
  const method = on ? "addEventListener" : "removeEventListener"
  document[method]("keydown", on_keydown, true)
  document[method]("focusin", on_focusin, true)
  document[method]("mousedown", on_mousedown, true)
}

// The top live trap. A panel that left the DOM without a release (a close
// that raced its own open) is dropped rather than left holding the keyboard.
function top() {
  while (traps.length > 0 && !traps[traps.length - 1].panel.isConnected) {
    traps.pop()
    if (traps.length === 0) {
      listen(false)
      unlockScroll()
    }
  }
  return traps[traps.length - 1]
}

// A press outside the top panel (the overlay) must not take focus out of
// it: with focus on the body, the panel's own key handlers hear nothing.
function on_mousedown(event) {
  const trap = top()
  if (trap != null && !trap.panel.contains(event.target)) event.preventDefault()
}

function on_keydown(event) {
  const trap = top()
  if (trap == null) return
  // Focus got out anyway (its element was removed): bring it back, and let
  // the panel hear an Escape that would have missed it.
  if (event.key !== "Tab" && !trap.panel.contains(document.activeElement)) {
    ;(targets(trap.panel)[0] ?? trap.panel).focus()
    if (event.key === "Escape" && !trap.panel.contains(event.target)) {
      event.stopPropagation()
      trap.panel.dispatchEvent(
        new KeyboardEvent("keydown", {
          key: "Escape",
          bubbles: true,
          cancelable: true,
        }),
      )
    }
    return
  }
  if (event.key !== "Tab") return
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
  if (typeof document === "undefined") return
  const panel = findPanel(selector)
  if (panel == null) return
  const again = traps.findIndex((trap) => trap.panel === panel)
  const saved = again === -1 ? document.activeElement : traps[again].saved
  if (again !== -1) traps.splice(again, 1)
  if (traps.length === 0) listen(true)
  traps.push({ panel, saved, selector })
  ;(targets(panel)[0] ?? panel).focus()
}

// Release the trap of the panel `selector` named when it was trapped.
// Closing the top modal hands focus back to its invoker. Closing one that
// has another above it only forgets it: the one above keeps the keyboard
// and inherits the invoker, so focus still ends up where it started.
export function releaseFocus(selector) {
  if (typeof document === "undefined") return
  const index = traps.findIndex((trap) => trap.selector === selector)
  if (index === -1) return
  const [trap] = traps.splice(index, 1)
  if (traps.length === 0) listen(false)
  if (index < traps.length) {
    traps[index].saved = trap.saved
    return
  }
  if (trap.saved != null && trap.saved.isConnected) {
    trap.saved.focus?.()
  } else {
    const below = top()
    if (below != null) (targets(below.panel)[0] ?? below.panel).focus()
  }
}

// The page stays locked for as long as any modal is trapped: `release`
// pops its trap first, so unlocking is a no-op while one remains below.
export function lockScroll() {
  if (typeof document === "undefined" || locked) return
  locked = true
  previous_overflow = document.body.style.overflow
  previous_padding = document.body.style.paddingRight
  // Hiding a classic scrollbar widens the page: pad the body by the same
  // amount, so nothing moves.
  const scrollbar = window.innerWidth - document.documentElement.clientWidth
  if (scrollbar > 0) {
    const padding = parseFloat(getComputedStyle(document.body).paddingRight) || 0
    document.body.style.paddingRight = `${padding + scrollbar}px`
  }
  document.body.style.overflow = "hidden"
}

export function unlockScroll() {
  if (typeof document === "undefined" || !locked || top() != null) return
  locked = false
  document.body.style.overflow = previous_overflow
  document.body.style.paddingRight = previous_padding
  previous_overflow = ""
  previous_padding = ""
}
