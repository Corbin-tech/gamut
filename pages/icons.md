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
- Path-only: children are `<path>` elements carrying `d` (plus optional
  `data-part`, `data-pivot`, `data-vector`, `data-tone`, and soft-style
  `data-role` attributes). Paths stay unmerged so per-subpath draw-on
  animation remains possible.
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

When an icon is meaningful on its own, use `icon.labeled` to expose it with
`role="img"` and an accessible name:

```gleam
status.help_circle(icon.labeled("Help"))
```

See [Accessibility](accessibility.html) for how gamut pairs icons with
tone-bearing components so color is never the only signal.

## The catalog

`gamut/ui/icons/catalog` (and `gamut/ui/icons/soft/catalog` for the soft
pilot) collect the icon render functions behind one typed list
(`catalog.all()`), for docs, showcase apps, and tooling. Their module docs
carry the warning worth repeating: **importing a catalog pulls every icon
into your bundle — do not use it in production code.** Import the category
modules you need instead.

## Styles and roadmap

There are two styles. **Stroke** is the full set. **Soft** is a second
drawing of the same names, piloted on 24 icons: larger 4px corners,
whole-pixel strokes, one keyline per icon, and a lighter second tone. A
solid style is still planned. The set carries no brand logos.

### Soft

The soft modules mirror the stroke ones, so changing the import changes
the style:

```gleam
import gamut/ui/icons/soft/actions

actions.trash([])
```

The pilot covers `trash`, `bell`, `lock`, `unlock`, `copy`, `download`,
`upload`, `refresh-cw`, `search`, `send`, `heart`, `star`, `bookmark`,
`mail`, `cog`, `plus`, `check`, `x`, `pencil`, `share`, `eye`, `calendar`,
`folder` and `user`. Masters live in `icons/soft/<category>/`; each
declares a keyline on the root (`data-keyline`) and a role on every path
(`data-role`). DESIGN.md has the rules the generator checks.

### Two-tone

Secondary parts of a soft icon are marked `data-tone="light"` and painted
with `--gamut-icon-tone`. The default mixes the text color toward the
page background at ≥ 3:1 contrast, so it follows light and dark mode and
any `color` you set (and solid/soft buttons override it to mix against
their own fill; `forced-colors` collapses it to `currentColor`):

```css
--gamut-icon-tone: color-mix(in oklch, currentColor 62%, var(--gamut-bg-app));
```

Set `--gamut-icon-tone: currentColor` on an icon or a wrapper for a plain
one-tone line icon.

## Motion

Twenty-four icons in each style carry one small motion. Nothing moves
until you ask for it:

```gleam
import gamut/ui/icons/actions
import gamut/ui/icons/icon

html.button([], [actions.trash([icon.animated()]), html.text("Delete")])
```

An animated icon plays once when the nearest enabled `button`, link or menu
item is hovered or takes keyboard focus. To play it from your own state,
pass `icon.play()` (which sets `data-play`) alongside `icon.animated()` and
remove it afterwards. It never loops, lasts 350ms at most, and does not run
under `prefers-reduced-motion`.

| Motion | What moves | Icons |
|---|---|---|
| `lift` | A part rises 2px and settles | `trash` (lid), `lock`, `unlock` (shackle), `calendar` (rings) |
| `swing` | Swings 10° around a pivot | `bell` |
| `rotate` | Turns by its symmetry period | `cog`, `refresh-cw`, `plus`, `x` |
| `draw` | The stroke draws itself | `check`, `mail` (flap), `share` (links) |
| `bounce` | Hops 2px | `bookmark`, `folder`, `user` (head) |
| `nudge` | Moves along its direction and returns | `download`, `upload`, `send`, `search`, `copy`, `pencil` |
| `pulse` | Scales to 112% and back | `heart`, `star`, `eye` (pupil) |

The amplitudes are tokens on the icon: `--gamut-icon-lift`,
`--gamut-icon-bounce`, `--gamut-icon-swing` (degrees, unitless) and
`--gamut-icon-pulse`. In a master, the motion is `data-motion` on the
root and `data-part="move"` on the paths that move; the generator fails
a motion whose frames leave the 24px canvas.

## Adding an icon

1. Write `icons/src/<category>/<name>.svg` following the grammar above
   (a `desc` comment is worth writing — it becomes the docstring).
2. Run `node tools/gen-icons.mjs` and `node tools/gen-icon-index.mjs` and
   fix anything they reject. If the icon is a simple mark that is small on
   purpose, add its name to `COMPACT`.
3. Look at it at 16, 20, and 24px next to its neighbours in the showcase,
   in light and dark (or run `node tools/gen-preview.mjs` for a quick 24px
   stroke sheet).
4. Commit the source SVG, the regenerated
   `src/gamut/ui/icons/<category>.gleam` (plus `catalog.gleam`), and
   `examples/showcase/src/showcase/icon_index.gleam`.
