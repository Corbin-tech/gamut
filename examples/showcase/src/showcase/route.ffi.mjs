// Hash routing for the showcase, plus the token lookup for component pages.

export function currentHash() {
  return window.location.hash
}

export function onHashChange(callback) {
  window.addEventListener("hashchange", () => callback(window.location.hash))
}

// A new page replaces the view: start at the top and put focus on the
// page heading, so a screen reader announces the new page.
export function focusPageHeading() {
  window.scrollTo(0, 0)
  const heading = document.querySelector("[data-page-heading]")
  if (heading != null) heading.focus({ preventScroll: true })
}

// Read a component stylesheet and report the tokens it defines (its
// override points) and the other tokens it reads, one name per line.
// The path is relative, so it works under any deploy base path.
export function fetchTokens(css, callback) {
  fetch(`components/${css}.css`)
    .then((response) => (response.ok ? response.text() : ""))
    .catch(() => "")
    .then((text) => {
      const source = text.replace(/\/\*[\s\S]*?\*\//g, "")
      const defined = new Set()
      for (const m of source.matchAll(/(--gamut-[a-z0-9-]+)\s*:/g)) defined.add(m[1])
      const read = new Set()
      for (const m of source.matchAll(/var\((--gamut-[a-z0-9-]+)/g)) {
        if (!defined.has(m[1])) read.add(m[1])
      }
      callback([...defined].sort().join("\n"), [...read].sort().join("\n"))
    })
}

// Back on the overview from a page: the browser looked for the anchor
// before the overview rendered, so scroll to it now.
export function scrollToAnchor(anchor) {
  const target = anchor === "" ? null : document.getElementById(anchor)
  if (target != null) target.scrollIntoView()
  else if (anchor === "") window.scrollTo(0, 0)
}

// Today in the visitor's time zone: [year, month (1-12), day].
export function today() {
  const now = new Date()
  return [now.getFullYear(), now.getMonth() + 1, now.getDate()]
}

// Reading direction lives on <html>, like gamut's theme attributes.
export function setDirection(rtl) {
  document.documentElement.dir = rtl ? "rtl" : "ltr"
}
