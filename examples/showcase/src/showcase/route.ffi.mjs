// Hash routing for the showcase, plus the token lookup for component pages.

export function currentHash() {
  return window.location.hash
}

export function onHashChange(callback) {
  window.addEventListener("hashchange", () => callback(window.location.hash))
  // A demo heading links to itself. On a component page the hash is the
  // route, so scroll there instead of navigating away from the page.
  document.addEventListener("click", (event) => {
    const link = event.target.closest?.('a[href^="#demo-"]')
    if (link == null || !window.location.hash.startsWith("#/")) return
    event.preventDefault()
    document.getElementById(link.hash.slice(1))?.scrollIntoView()
  })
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

// Scroll spy for the overview nav: report the section that crosses the
// upper middle of the viewport. One observer at a time.
let sectionObserver = null
let lastSection = ""

export function observeSections(callback) {
  sectionObserver?.disconnect()
  lastSection = ""
  const sections = [...document.querySelectorAll("section.showcase-section[id]")]
  sectionObserver = new IntersectionObserver(
    () => {
      // The current section is the last one whose top has passed 35% of
      // the viewport. Measured, not taken from the entries: a jump can
      // skip sections without a crossing being reported for them.
      let id = sections[0]?.id ?? ""
      for (const section of sections) {
        if (section.getBoundingClientRect().top <= innerHeight * 0.35) id = section.id
      }
      // Report changes only: every report re-renders the page.
      if (id === lastSection) return
      lastSection = id
      callback(id)
      revealNavLink(id)
    },
    { rootMargin: "-35% 0px -64% 0px" },
  )
  for (const section of sections) sectionObserver.observe(section)
}

export function stopObservingSections() {
  sectionObserver?.disconnect()
  sectionObserver = null
  lastSection = ""
}

// Keep the current link visible in the nav strip by scrolling the strip
// sideways only. scrollIntoView would also scroll the page, which fights
// the visitor's own scrolling.
function revealNavLink(id) {
  const strip = document.querySelector(".showcase-nav")
  const link = strip?.querySelector(`a[href="#${id}"]`)
  if (link == null) return
  const left = link.offsetLeft - strip.offsetLeft
  const right = left + link.offsetWidth
  if (left < strip.scrollLeft) strip.scrollTo({ left: left - 16 })
  else if (right > strip.scrollLeft + strip.clientWidth)
    strip.scrollTo({ left: right - strip.clientWidth + 16 })
}

export function setHash(hash) {
  window.location.hash = hash
}

export function copyText(text, callback) {
  if (!navigator.clipboard?.writeText) {
    callback(false)
    return
  }
  try {
    navigator.clipboard.writeText(text).then(
      () => callback(true),
      () => callback(false),
    )
  } catch {
    callback(false)
  }
}

// The skip link: put focus on the page's <main>, which scrolls it into
// view. The hash stays as it is, because the hash is the route.
export function focusMain() {
  document.getElementById("main")?.focus()
}

export function setTitle(title) {
  document.title = title
}

// The component sidebar is a scroll box: bring the current page's link
// into it without moving the page.
export function revealCurrent() {
  const box = document.querySelector(".page-layout .gamut-sidebar")
  const link = box?.querySelector('[aria-current="page"]')
  if (link == null) return
  const top =
    link.getBoundingClientRect().top -
    box.getBoundingClientRect().top +
    box.scrollTop
  if (top < box.scrollTop || top + link.offsetHeight > box.scrollTop + box.clientHeight) {
    box.scrollTop = top - box.clientHeight / 2
  }
}

// The customizer's hue and radius, remembered with the brand.
export function saveCustom(hue, radius) {
  try {
    localStorage.setItem("showcase-custom", `${hue},${radius}`)
  } catch {}
}

export function clearCustom() {
  try {
    localStorage.removeItem("showcase-custom")
  } catch {}
}

// [hue, radius], or [-1, -1] when nothing is saved.
export function savedCustom() {
  try {
    const raw = localStorage.getItem("showcase-custom") ?? ""
    if (!/^\d+,\d+$/.test(raw)) return [-1, -1]
    const [hue, radius] = raw.split(",").map(Number)
    if (hue >= 0 && hue <= 360 && radius >= 0 && radius <= 24) return [hue, radius]
  } catch {}
  return [-1, -1]
}
