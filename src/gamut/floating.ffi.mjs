// gamut floating FFI — light dismiss (JS tier). A no-op in
// gamut_floating_ffi.erl: the server has no pointer.

const watchers = new Map()

export function watchOutside(id, callback) {
  unwatchOutside(id)
  const onPointerDown = (event) => {
    const root = document.getElementById(id)
    if (root != null && root.contains(event.target)) return
    unwatchOutside(id)
    callback()
  }
  // Defer one task, so the press that opened the overlay does not close it.
  const timer = setTimeout(() => document.addEventListener("pointerdown", onPointerDown, true))
  watchers.set(id, () => {
    clearTimeout(timer)
    document.removeEventListener("pointerdown", onPointerDown, true)
  })
}

export function unwatchOutside(id) {
  const stop = watchers.get(id)
  if (stop != null) {
    stop()
    watchers.delete(id)
  }
}
