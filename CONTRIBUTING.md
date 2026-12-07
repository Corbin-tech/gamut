# Contributing to gamut

gamut is a pre-release design system for [Lustre](https://lustre.build). The
token contract, component APIs, and design gates are semver'd public surface —
treat changes to them as breaking until v1.0.

## Requirements

- [Gleam](https://gleam.run/) 1.19.2 (CI pins this version)
- Node.js 22+ (the `tools/*.mjs` scripts; CI uses 22)
- A browser for the showcase

## Setup

```sh
gleam deps download
```

## Everyday commands

```sh
tools/ci.sh                         # every CI check below, one line each
tools/browser-tests.sh              # build the showcase, then drive it in
                                    # headless Chrome (keyboard, focus, axe)
gleam test                          # unit tests (gleeunit)
gleam build                         # Erlang target
gleam build --target javascript     # JS target
node tools/check-design.mjs         # design gates: contrast matrix, fluid
                                    # zoom-safety, component-CSS grammar
node tools/gen-icons.mjs --check    # icon grammar (stroke, viewBox, safe zone)
node tools/gen-scales.mjs           # regenerate priv/static/gamut-scales.css
node tools/gen-icons.mjs            # regenerate src/gamut/ui/icons
node tools/gen-tokens.mjs           # regenerate the gamut/tokens constants
node tools/gen-bundle.mjs           # regenerate priv/static/gamut.min.css
```

CI (`.github/workflows/ci.yml`) runs `tools/ci.sh`, which also runs the
generators and fails if any of them changes a file — **generated files must
be committed in sync**: run the generators and commit the result with any change
to `tools/scale-core.mjs`, the icon masters, or a token in the CSS.

## Showcase

```sh
cd examples/showcase
./dev.sh                            # copies priv/static + static/ into assets/
gleam run -m lustre/dev start       # http://localhost:1234
```

`assets/`, `build/`, and `.lustre/` under `examples/showcase/` are generated
and gitignored — never commit them.

## Rules for component changes

1. **Semantic tokens only.** Component CSS reads `--gamut-*` semantic tokens;
   primitive scale steps (`--gamut-gray-9`, …), gradients, `backdrop-filter`,
   ad-hoc radii/shadows, and literal transition durations are CI failures.
2. **APG contracts are the behavior.** Keyboard and ARIA wiring follows the
   WAI-ARIA APG pattern the component names in its docstring (tabs, dialog-modal,
   alertdialog, accordion, disclosure, tooltip, switch…). If you change the
   wiring, change the docstring and the tests.
3. **Accessibility floor (WCAG 2.2 AA):** visible 2px focus ring (the global
   `:focus-visible` outline), pointer targets ≥ 24×24 CSS px, contrast ≥ 4.5:1
   (gated), no color-only state, `prefers-reduced-motion` collapses every
   duration token and stops infinite animations.
4. **Tests required.** Every component has a `test/<name>_test.gleam` covering
   the class/ARIA matrix and the attrs-merge contract. Keep `gleam test` green.
   Behaviour that needs a browser (a key handler, an effect, FFI, focus)
   gets a test in `tools/browser/tests/` against its showcase demo.
5. **Types over strings.** Variants, sizes, tones, and sides are Gleam custom
   types — invalid UI must not compile.
6. **Every visible or announced string is a prop** with an English default,
   so it can be translated.

## Releasing

1. Run `tools/ci.sh`. Every check must pass.
2. Set the new version in `gleam.toml`, `src/gamut.gleam` (`version`), and
   the header of `priv/static/gamut.css`. The "versions agree" check fails
   if they differ. Also update the `gamut` entry in
   `examples/showcase/manifest.toml`, or the showcase build fails.
3. In `CHANGELOG.md`, replace "unreleased" with the date. List each
   breaking change under "Breaking", as the
   [stability policy](pages/stability.md) requires.
4. Commit, then tag: `git tag v<version>`.
5. Push the commit and the tag, then run `gleam publish`. It asks for your
   Hex credentials and publishes the package and the HexDocs.

## Commit style

Short imperative subject, body explains why. Generated-file changes ride along
with their generator change. Do not commit build artifacts, `dist/`, `.lustre/`,
or `.DS_Store`.
