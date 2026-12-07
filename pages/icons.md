# Icons

gamut ships its own stroke-grammared icon set: 132 masters across 13
category modules (`actions`, `commerce`, `communication`, `data`,
`environment`, `files`, `form`, `media`, `navigation`, `security`, `status`,
`time`, `users`). Icons are generated into typed Gleam functions — there is
no icon font, no sprite, no runtime lookup. The grammar is specified in
`DESIGN.md` and enforced by code generation.

## The grammar

Every source icon is a plain SVG obeying one shape:

- 24px grid (`viewBox="0 0 24 24"`), with a 1px safe zone at the edges.
- 2px stroke, round caps and joins, `fill="none"`, `stroke="currentColor"`.
- Path-only: children are `<path>` elements carrying a single `d` attribute.
  Paths stay unmerged so per-subpath draw-on animation remains possible.
- Straight horizontal and vertical strokes sit on the 0.5px grid. Curves
  and diagonals are free.
- Keylines, stroke included: circle 20, square 18–19, portrait 16×20,
  landscape 20×16.
- Optical size: the longest side of the drawn box is 16–18px, measured on
  the stroke centerline (18–20px inked), and the box is centered within
  1.5px. Compact marks (chevrons, `x`, `plus`, `minus`, `check`, the dot
  rows, `arrow-up-right`) may be as small as 12px.
- A standalone dot is a small circle (radius 0.5–1.25), not a zero-length
  stroke, so it does not vanish at 16px. The tittles of `info-circle`,
  `help-circle`, `alert-circle` and `alert-triangle` stay 2px.
- Closed shapes round their corners: 2px on elements 8px or larger, 1px on
  smaller ones.
- Kebab-case file names; an optional `<!-- desc: … -->` comment becomes the
  generated function's docstring.

```html
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none"
     stroke="currentColor" stroke-width="2" stroke-linecap="round"
     stroke-linejoin="round">
  <!-- desc: Single tick stroke — completion. -->
  <path d="M4.5 12.5l5 5L19.5 7"/>
</svg>
```

## The pipeline

```
icons/src/<category>/<name>.svg
  → node tools/gen-icons.mjs
  → src/gamut/ui/icons/<category>.gleam
```

`gen-icons.mjs` is validate-then-codegen:

- **Validate.** Root attributes must match the grammar exactly; path data is
  walked command by command by a coordinate walker that tracks the cursor
  (so relative commands validate as absolute points) and fails any endpoint
  outside the 24px grid. Control points may sit off-grid. Points inside the
  1px safe zone are counted as warnings, not errors — some glyphs
  deliberately touch it. A straight horizontal or vertical segment off the
  0.5px grid fails. The walker also flattens every curve to find the icon's
  drawn box, and fails an icon whose longest side is outside 16–18px (12px
  for the compact marks, listed in `COMPACT` in the generator) or whose box
  is more than 1.5px off center. Kebab-case names are enforced, including
  aliases.
- **Codegen.** One typed Gleam function per icon is written into its
  category module; a few discoverability aliases also emit (`close` for
  `x`, `edit` for `pencil`, `settings` for `cog`, `delete` for `trash`,
  `email` for `mail`, `spinner` for `loader`, `more` for
  `more-horizontal`). Because each icon is its own function, unused
  icons are tree-shaken at the function level by any ES-module bundler.
- **`--check`.** `node tools/gen-icons.mjs --check` runs validation without
  writing anything — the CI gate. Add `--stats` to print each icon's drawn
  box and offset, or `--verbose` to list the safe-zone warnings.

For visual QA, `node tools/gen-preview.mjs` builds `icons/preview.html`
(every icon inline, labeled, with a light/dark toggle). It is dev-only and
gitignored.

## Usage

Import a category module and call the icon function with attributes:

```gleam
import gamut/ui/icons/status
import gamut/ui/button
import lustre/element/html

button.button(
  props: button.props(),
  attrs: [],
  content: [
    status.check_circle([]),
    html.text("Saved"),
  ],
)
```

Icons are **decorative by default**: the shared root in
`gamut/ui/icons/icon` bakes `aria-hidden="true"`, so screen readers skip
them and their meaning must come from adjacent text. Icons size themselves
from the font (`.gamut-icon` is a 1em square, optically baseline-aligned)
and inherit color through `currentColor`. Your attributes win by name and
`class` values concatenate.

The stroke weight is a token. `--gamut-icon-stroke` is in grid units (the
grid is 24) and defaults to `2`, the weight the set is drawn at. Set it on
`:root` or on any ancestor:

```css
.toolbar {
  --gamut-icon-stroke: 1.5;
}
```

When an icon is meaningful on its own, flip the default and label it:

```gleam
status.help_circle([
  attribute.attribute("aria-hidden", "false"),
  attribute.attribute("role", "img"),
  attribute.aria_label("Help"),
])
```

See [Accessibility](accessibility.html) for how gamut pairs icons with
tone-bearing components so color is never the only signal.

## The catalog

`gamut/ui/icons/catalog` collects the icon render functions behind one
typed list (`catalog.all()`), for docs, showcase apps, and tooling. Its
module doc carries the warning worth repeating: **importing it pulls every
icon into your bundle — do not use it in production code.** Import the
category modules you need instead.

## Styles and roadmap

v0.1 is stroke-only. Solid and duotone styles are planned, derived from
the same shape grammar — duotone as a token-driven second layer at reduced
opacity — so a glyph keeps one geometry across styles. The set carries no
brand logos.

## Adding an icon

1. Write `icons/src/<category>/<name>.svg` following the grammar above
   (a `desc` comment is worth writing — it becomes the docstring).
2. Run `node tools/gen-icons.mjs` and fix anything it rejects. If the icon
   is a simple mark that is small on purpose, add its name to `COMPACT`.
3. Look at it at 16, 20, and 24px next to its neighbours, in light and
   dark (`node tools/gen-preview.mjs`, or the showcase).
4. Commit both: the source SVG and the regenerated
   `src/gamut/ui/icons/<category>.gleam` (plus `catalog.gleam`).
