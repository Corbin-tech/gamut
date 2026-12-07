// gamut toast FFI — auto-dismiss timers that wait while the user is
// reading (WCAG 2.2.1), and focus that survives a dismissal.

const REGION = ".gamut-toast-region"
const DISMISS = ".gamut-toast__dismiss"

const timers = new Set()
let held = false
let listening = false
// The last element focused outside the region: where focus goes back to
// when the last toast is dismissed from the keyboard.
let outside = null

function now() {
  return globalThis.performance.now()
}

function run(timer) {
  timer.started = now()
  timer.handle = globalThis.setTimeout(() => {
    timers.delete(timer)
    timer.callback()
  }, timer.remaining)
}

function pause(timer) {
  if (timer.handle === 0) return
  globalThis.clearTimeout(timer.handle)
  timer.handle = 0
  timer.remaining = Math.max(timer.remaining - (now() - timer.started), 0)
}

// Timers stop while the pointer is over the region or focus is inside it,
// and carry on with the time they had left.
function check() {
  if (typeof document === "undefined") return
  const hold = document.querySelector(`${REGION}:hover, ${REGION}:focus-within`) != null
  if (hold === held) return
  held = hold
  for (const timer of timers) (held ? pause : run)(timer)
}

// focusout / pointerout fire before :focus-within / :hover finish updating.
function deferredCheck() {
  queueMicrotask(check)
}

function on_focusin(event) {
  if (event.target.closest?.(REGION) == null) outside = event.target
  check()
}

// A dismissed toast takes its button, and so the focus, with it. Move
// focus to the next toast's button, or back to where it was before.
function on_click(event) {
  const button = event.target.closest?.(DISMISS)
  if (button == null) return
  const wasFocused = document.activeElement === button
  const region = button.closest(REGION)
  const after = () => {
    if (button.isConnected || region == null) return
    if (wasFocused) {
      const active = document.activeElement
      if (
        active == null ||
        active === document.body ||
        active === document.documentElement
      ) {
        const next = region.querySelector(DISMISS)
        if (next != null) next.focus()
        else if (outside != null && outside.isConnected) outside.focus()
      }
    }
    check()
  }
  requestAnimationFrame(() => requestAnimationFrame(after))
}

function listen() {
  if (listening || typeof document === "undefined") return
  listening = true
  document.addEventListener("pointerover", check, true)
  document.addEventListener("pointerout", deferredCheck, true)
  document.addEventListener("focusout", deferredCheck, true)
  document.addEventListener("focusin", on_focusin, true)
  document.addEventListener("click", on_click, true)
  if (typeof window !== "undefined") {
    window.addEventListener("blur", deferredCheck)
  }
}

listen()

export function setTimeout_(ms, callback) {
  if (typeof document === "undefined") {
    globalThis.setTimeout(callback, ms)
    return
  }
  check()
  const timer = { remaining: ms, started: 0, handle: 0, callback }
  timers.add(timer)
  if (!held) run(timer)
}
