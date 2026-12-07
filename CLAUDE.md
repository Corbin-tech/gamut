# gamut — agent notes

Gleam design system for Lustre. Read DESIGN.md for the token contract and
CONTRIBUTING.md for the component rules. ROADMAP.md is the plan.

- Check everything with `tools/ci.sh`. It is the same script CI runs and it
  prints one line per check. Do not run the steps one at a time unless one
  fails.
- Generated files: never edit by hand. Change the generator, run it, and
  commit both.
  - `priv/static/gamut-scales.css` and `src/gamut/internal/scales.gleam` ←
    `tools/gen-scales.mjs` (curves in `tools/scale-core.mjs`)
  - `src/gamut/ui/icons/*.gleam` ← `tools/gen-icons.mjs`
    (masters in `icons/src/`, soft style in `icons/soft/`)
  - `examples/showcase/src/showcase/icon_index.gleam` ←
    `tools/gen-icon-index.mjs` (reads the icon catalog; run it after
    `gen-icons.mjs`)
  - the constants block of `src/gamut/tokens.gleam` ← `tools/gen-tokens.mjs`
    (reads the stylesheets; run it after you add or rename a token)
  - `priv/static/gamut.min.css` ← `tools/gen-bundle.mjs` (run it after any
    change under `priv/static`; do not read it)
  - `priv/static/brands/*.css` ← `gleam run -m gamut/brand -- <name> <hue>`
- Do not read the generated icon modules, `docs/*.png`, `build/`,
  `manifest.toml`, or `examples/showcase/{build,assets}`. Grep them if you
  need one fact.
- A new component needs: `src/gamut/ui/<name>.gleam` (APG link in the module
  doc), `priv/static/components/<name>.css` imported in `priv/static/gamut.css`,
  `test/<name>_test.gleam`, a showcase demo, an entry in
  `examples/showcase/src/showcase/reference.gleam` plus a `component_demo`
  arm (its component page), a row in `pages/accessibility.md`, and a
  CHANGELOG line. Run `node tools/gen-tokens.mjs` if it adds tokens.
