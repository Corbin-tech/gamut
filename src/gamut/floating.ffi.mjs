// gamut floating FFI — light dismiss (JS tier). A no-op in
// gamut_floating_ffi.erl: the server has no pointer.

const watchers = new Map()

export function watchOutside(id, callback) {
  if (typeof document === "undefined") return
  unwatchOutside(id)
  const outside = (event) => {
    const root = document.getElementById(id)
    if (root != null && root.contains(event.target)) return
    unwatchOutside(id)
    callback()
  }
  // The press that opened the overlay has already passed the document's
  // capture phase, so listening at once cannot hear it. Focus that moves
  // outside (Tab) dismisses too: an open overlay never sits behind the user.
  document.addEventListener("pointerdown", outside, true)
  document.addEventListener("focusin", outside, true)
  watchers.set(id, () => {
    document.removeEventListener("pointerdown", outside, true)
    document.removeEventListener("focusin", outside, true)
  })
}

export function unwatchOutside(id) {
  const stop = watchers.get(id)
  if (stop != null) {
    stop()
    watchers.delete(id)
  }
}
