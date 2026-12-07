<p align="center"><img src="https://raw.githubusercontent.com/Corbin-tech/gamut-components/main/docs/logo.svg" alt="The gamut logo: a giraffe in a rainbow birthday hat" width="120"></p>

# gamut

[![CI](https://github.com/Corbin-tech/gamut-components/actions/workflows/ci.yml/badge.svg)](https://github.com/Corbin-tech/gamut-components/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://github.com/Corbin-tech/gamut-components/blob/main/LICENSE)
[![gleam](https://img.shields.io/badge/gleam-%3E%3D%201.18.0-ffaff3.svg)](https://gleam.run/)

The opinionated design system for [Lustre](https://lustre.build) — typed Gleam UI primitives, a locked semantic CSS token contract, built-in fluid response scales, and subtle, spec-derived motion.

> **Status:** pre-1.0. Minor releases can break the API; see the [stability policy](https://hexdocs.pm/gamut/stability.html).

![gamut showcase — light mode](https://raw.githubusercontent.com/Corbin-tech/gamut-components/main/docs/showcase-light.png)
![gamut showcase — dark mode](https://raw.githubusercontent.com/Corbin-tech/gamut-components/main/docs/showcase-dark.png)
![gamut showcase — button component detail](https://raw.githubusercontent.com/Corbin-tech/gamut-components/main/docs/showcase-buttons.png)

## Why gamut

- **Typed primitives.** Variants and sizes are Gleam custom types — invalid UI does not compile.
- **Locked token contract.** Components read *only* semantic `--gamut-*` tokens. Token names are semver’d public API: you theme by setting values, never renaming. Your unlayered `:root` always wins, and the empty `gamut.overrides` layer is the escape hatch.
- **Fluid by default.** Type and space interpolate 320→1240px with a zoom-safety guarantee (`max ≤ 2.5 × min`), so 500% zoom never traps text.
- **Motion as policy.** ≤200ms, transform/opacity for per-frame motion (the only layout transitions are the documented `progress` width and `collapsible` height), `prefers-reduced-motion` honored. Every animation must pass three tests: understandability, clarity-if-removed, zero performance degradation.
- **Restrained defaults, enforced in CI.** No gradients in defaults, no glassmorphism, tokenized radius and shadow, and a self-hosted default face (Instrument Sans).

## Install

```sh
gleam add gamut
```

To track unreleased work on `main`, use a git dependency instead. Pin `ref` to a commit SHA for reproducible builds:

```toml
[dependencies]
gamut = { git = "https://github.com/Corbin-tech/gamut-components", ref = "main" }
```

Copy the stylesheet and fonts into the directory your app serves static files from. They ship in the package’s `priv/static/`; with Lustre dev tools that directory is `assets/`:

```sh
gleam deps download
mkdir -p assets
cp -R build/packages/gamut/priv/static/. assets/
```

Run the copy again after you upgrade gamut. A server (Wisp, Mist) can skip the copy and serve the package’s `priv/static/` directory directly.

Then link it. `gamut.min.css` is the whole system in one minified file:

```html
<link rel="stylesheet" href="/gamut.min.css" />
```

`gamut.css` is the same styles as readable source: one `@import` per component, for development or for linking a subset of `components/*.css` yourself.

```gleam
import gamut/ui/button
import lustre/element/html

fn view() {
  button.button(
    props: button.props(),
    attrs: [],
    content: [html.text("Save")],
  )
}
```

## Theming

Either stylesheet pulls in the generated color scales, the default face (Instrument Sans), and every component stylesheet. Pick a mode with `data-theme` and a brand preset with `data-brand` on the `<html>` element. Theming is root-level by design: semantic tokens are `var()` chains that resolve where they are declared, so setting the attributes on a wrapper would swap primitives but not semantics (see the Theming guide in the docs).

```gleam
import gamut/theme

// on the html element (SSR), or at runtime with theme.set / theme.set_brand:
// theme.mode(theme.Dark), theme.brand("tidewater")
```

Set token values from Gleam with the typed `gamut/tokens` module (a length on a color token does not compile), and generate your own brand preset without Node: `gleam run -m gamut/brand -- <name> <hue> > brands/<name>.css` (stay clear of the status hues: 150/75/25/250).

## Showcase

**[corbin-tech.github.io/gamut-components](https://corbin-tech.github.io/gamut-components/)** — every component, token, and icon with live theme and brand toggles, plus [one page per component](https://corbin-tech.github.io/gamut-components/#/components): the live demo, its code, the APG pattern it follows, and the tokens it reads.

Run it locally:

```sh
cd examples/showcase && ./dev.sh && gleam run -m lustre/dev start
```

## Quality gates

```sh
tools/ci.sh                  # every CI check, one line each
node tools/check-design.mjs  # only the design gates
```

The design gates are the CI-enforceable rules: a WCAG contrast matrix over every semantic pair across light, dark, and each brand preset; the `max ≤ 2.5 × min` zoom-safety rule for fluid tokens; and the component-CSS grammar (semantic tokens only, no gradients, token-only radius/shadow, motion-token durations). Runs on every push via `.github/workflows/ci.yml`.

## Roadmap

v0.1 "Foundation" is the token contract, fluid scales, motion system, brand presets, 25 typed components, and the stroke icon set (132 icons today). v0.2 "Overlays" adds the anchor-positioning engine and nine more: popover, dropdown menu, select, toast, slider, table, pagination, toggle, and label. v0.3 "Power patterns" adds combobox, command palette, date picker, navigation menu, context menu, hover card, scroll area, resizable panels, and sidebar, with every string a prop for translation. See [ROADMAP.md](https://github.com/Corbin-tech/gamut-components/blob/main/ROADMAP.md) for what comes next.

## Documentation

- [DESIGN.md](https://github.com/Corbin-tech/gamut-components/blob/main/DESIGN.md) — the token contract, motion policy, design principles, icon grammar.
- [Stability policy](https://hexdocs.pm/gamut/stability.html) — what is public API and what a 0.x release may change.
- [CONTRIBUTING.md](https://github.com/Corbin-tech/gamut-components/blob/main/CONTRIBUTING.md) — dev setup, quality gates, and the rules for component changes.
- Each component module is documented with its Gleam type signatures and the tokens it consumes.

## License

The code is MIT-licensed (see [LICENSE](https://github.com/Corbin-tech/gamut-components/blob/main/LICENSE)). The bundled Instrument Sans font in `priv/static/fonts/` is licensed separately under the SIL Open Font License 1.1 ([`priv/static/fonts/OFL.txt`](https://github.com/Corbin-tech/gamut-components/blob/main/priv/static/fonts/OFL.txt)).
