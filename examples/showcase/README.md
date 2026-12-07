# gamut showcase

The gamut design system's living showcase: every component, token, and icon
on one page, with working theme (light/dark) and brand
(default/tidewater/flare) toggles. It is a plain Lustre application that
consumes the library exactly as documented — every interactive component
follows its module's wiring recipe (tabs keyboard contract, dialog
trap/release, controlled form controls).

## Run it

From this directory (`examples/showcase`):

```sh
./dev.sh
gleam run -m lustre/dev start
```

Then open <http://localhost:1234>.

- `./dev.sh` copies the library's static tree (`gamut.css`,
  `gamut-scales.css`, `fonts/`, `brands/`) plus this app's own `static/`
  files into `assets/` — the directory lustre_dev_tools serves at `/`.
- `gleam build` (or `gleam check`) verifies the app compiles.
- `./build.sh` writes a static site to `dist/` with relative URLs, so it
  works under any base path. `.github/workflows/pages.yml` runs it and
  deploys `dist/` to GitHub Pages on every push to `main`.

## Component pages

`#/components` lists every `gamut/ui` module, and `#/components/<module>`
shows one: the live demo, the code that renders it, the accessibility
pattern it follows, and the tokens it reads. The reference data lives in
`src/showcase/reference.gleam`. The token lists are read at runtime from
the component's own stylesheet, so they cannot go out of date. A new
component needs a `reference.gleam` entry and a `component_demo` arm in
`src/showcase.gleam`.

> **Why not `gleam run -m lustre_dev_tools serve`?** This project pins
> lustre_dev_tools 2.x, whose CLI is the `lustre/dev` module with a `start`
> command — verified against its source in `build/packages/lustre_dev_tools`.
> There is no `lustre_dev_tools` root module and no `serve` command in 2.4.0;
> that spelling belongs to the 1.x series.

> **Where is `index.html`?** There isn't one to edit. In 2.x, both the dev
> server and `build` generate the page from the `[tools.lustre.html]` table
> in `gleam.toml` (title + stylesheet links, resolved from `assets/`). The
> mount point is the generated `<div id="app">`, stretched to the full
> viewport by `showcase.css`.

## Structure

```
examples/showcase/
├── gleam.toml           app config + the generated page's head (title, styles)
├── dev.sh               copies library statics + static/ into assets/
├── build.sh             static build for GitHub Pages (relative URLs)
├── static/
│   ├── showcase.css     page chrome (layout, grids); theme lands on <html>
│   └── avatar.svg       stand-in portrait for the image-avatar demo
└── src/
    ├── showcase.gleam   the app: model/update/view, sticky header, 11 sections,
    │                    hash routes for the component pages
    └── showcase/
        ├── reference.gleam   one entry per component: summary, pattern, code
        └── route.ffi.mjs     hash routing, page focus, token lookup
```

Sections, in page order: tokens (color scales in both modes, radius,
elevation, fluid type and space scales) · typography · buttons · form
controls · data display · feedback · disclosures (tabs, accordion,
collapsibles, tooltip) · dialogs (dialog, alert dialog, sheet) · overlays
(popover, dropdown menu, select, toast, slider, toggle, label, table,
pagination) · power patterns (combobox, command palette, date picker,
hover card, navigation menu, context menu, resizable panels, scroll area,
sidebar) · icons
(the library's `gamut/ui/icons/catalog`, all 105 glyphs).

## Theming

Theming follows the library's contract: it lives on the document root.
The model keeps the color mode and brand preset; the header toggles
dispatch messages whose `update` arms return `theme.set` /
`theme.set_brand` effects, which set `data-theme` / `data-brand` on
`<html>` — so every scope on the page resolves. The default brand is the
empty string, which clears `data-brand`.

The two color-scale panels in the Tokens section are a deliberate
exception: each pins its own mode with a `data-theme` attribute. Primitives
re-declare at any scope while semantic `var()` chains resolve at `:root`,
so the panel chrome consumes primitive variables directly to stay
scope-correct inside its own mode — the documented escape hatch.

