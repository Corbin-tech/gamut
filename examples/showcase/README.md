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
├── static/
│   ├── showcase.css     page chrome (layout, grids) + one library workaround
│   └── avatar.svg       stand-in portrait for the image-avatar demo
└── src/
    ├── showcase.gleam   the app: model/update/view, sticky header, 9 sections
    └── showcase/
        └── icons.gleam  the full 105-icon catalog (see library notes)
```

Sections, in page order: tokens (color scales in both modes, radius,
elevation, fluid type and space scales) · typography · buttons · form
controls · data display · feedback · disclosures (tabs, accordion,
collapsibles, tooltip) · dialogs (dialog, alert dialog, sheet) · icons.

## Library notes (v0.1 workarounds, reported upstream)

1. **`icons/catalog.gleam` is stale.** `catalog.all()` returns only two
   entries ("pencil", "x") because `tools/gen-icons.mjs` pushes to the
   catalog only inside its alias loop — icons without aliases never make
   the list. This app ships its own catalog (`src/showcase/icons.gleam`)
   with all 105 masters so the Icons section is complete.
2. **Wrapper-level theming stops at the semantic tier.** gamut's semantic
   tokens (`--gamut-text`, `--gamut-bg-app`, the border/primary/tone
   groups) are declared only on `:root` as `var()` chains into the
   primitives. CSS substitutes those references on the element where the
   property is *declared*, so a wrapper carrying `data-theme`/`data-brand`
   re-declares the primitives at its scope (the scale and preset files do
   target any element) but the semantic tier keeps its `:root`-resolved
   values. `theme.gleam` documents wrapper theming as working on any
   element; today only the primitives, `--gamut-surface`,
   `--gamut-shadow-strength`, and `--gamut-overlay` actually follow.
   `static/showcase.css` re-declares the same chains at every
   `[data-theme]`/`[data-brand]` scope — unlayered CSS, the documented
   escape hatch — so the toggles work on the wrapper element as the library
   intends.
