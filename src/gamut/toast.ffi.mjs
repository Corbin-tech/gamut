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
  globalThis.clearTimeout(timer.handle)
  timer.remaining = Math.max(timer.remaining - (now() - timer.started), 0)
}

// Timers stop while the pointer is over the region or focus is inside it,
// and carry on with the time they had left.
function check() {
  const hold = document.querySelector(`${REGION}:hover, ${REGION}:focus-within`) != null
  if (hold === held) return
  held = hold
  for (const timer of timers) (held ? pause : run)(timer)
}

function on_focusin(event) {
  if (event.target.closest?.(REGION) == null) outside = event.target
  check()
}

// A dismissed toast takes its button, and so the focus, with it. Move
// focus to the next toast's button, or back to where it was before.
function on_click(event) {
  const button = event.target.closest?.(DISMISS)
  if (button == null || document.activeElement !== button) return
  const region = button.closest(REGION)
  const after = () => {
    if (button.isConnected || region == null) return
    const active = document.activeElement
    if (active != null && active !== document.body) return
    const next = region.querySelector(DISMISS)
    if (next != null) next.focus()
    else if (outside != null && outside.isConnected) outside.focus()
    check()
  }
  requestAnimationFrame(() => requestAnimationFrame(after))
}

function listen() {
  if (listening || typeof document === "undefined") return
  listening = true
  for (const type of ["pointerover", "pointerout", "focusout"]) {
    document.addEventListener(type, check, true)
  }
  document.addEventListener("focusin", on_focusin, true)
  document.addEventListener("click", on_click, true)
}

listen()

export function setTimeout_(ms, callback) {
  const timer = { remaining: ms, started: 0, handle: 0, callback }
  timers.add(timer)
  check()
  if (!held) run(timer)
}
