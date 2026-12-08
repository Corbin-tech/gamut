# Theming

gamut is themed by **setting token values, never renaming them**. Token names
are semver'd public API: renaming or removing one is a breaking change. The
values they hold — every color, radius, shadow, and duration — are yours.
This page is the contract from `DESIGN.md` in practice; the stylesheet it
describes ships in the package as `priv/static/gamut.min.css` (a single
minified bundle for production) and `priv/static/gamut.css` (readable source
with one `@import` per component).

## The layer stack

gamut styles live in CSS cascade layers, declared once in `gamut.css`:

```css
@layer gamut.third-party, gamut.tokens, gamut.reset, gamut.base,
  gamut.components, gamut.utilities, gamut.overrides;
```

The order is public API, declared once and never reordered, because the
cascade resolves conflicts by layer order — reordering silently changes which
rules win. Three consequences:

- `gamut.overrides` comes last, so it beats every other gamut layer. It ships
  empty; it is the documented escape hatch.
- `gamut.reset` sits after `gamut.third-party`, so gamut's reset never wipes
  styles from libraries you loaded first.
- Every gamut layer is beaten by *unlayered* CSS — which is why a plain
  `:root` block in your own stylesheet wins against the tokens layer no
  matter what.

## Three token tiers

| Tier | Naming rule | Who may consume it |
|---|---|---|
| Primitive | `--gamut-{family}-{step}`, e.g. `--gamut-accent-9` | Theme files only. Components never reference these. |
| Semantic | `--gamut-{role}`, e.g. `--gamut-primary`, `--gamut-text-muted` | The only tier gamut components consume. Theme with it freely. |
| Component | `--gamut-{component}-{property}`, e.g. `--gamut-input-height` | Per-component override points, scoped to the component's class. |

Primitive scales (`gray`, `accent`, `success`, `warning`, `danger`, `info`,
steps 1–12) are generated into `priv/static/gamut-scales.css`. Each step has
one designed use: 1–5 surfaces, 6–8 borders, 9–10 solids, 11–12 text. A CI
gate (`tools/check-design.mjs`) fails any component stylesheet that
references a primitive directly, so the indirection through semantic tokens
is enforced, not aspirational.

## The semantic vocabulary

All defaults below live in the `gamut.tokens` layer. Grouped as declared in
`gamut.css`:

| Group | Tokens |
|---|---|
| Surfaces & text | `--gamut-bg-app`, `--gamut-bg-subtle`, `--gamut-surface`, `--gamut-text`, `--gamut-text-muted` |
| Element surfaces | `--gamut-bg-element`, `--gamut-bg-element-hover`, `--gamut-bg-element-active` |
| Borders | `--gamut-border-subtle`, `--gamut-border`, `--gamut-border-hover`, `--gamut-border-control`, `--gamut-border-control-hover` |
| Primary | `--gamut-primary`, `-primary-hover`, `-primary-active`, `-primary-fg`, `-primary-subtle`, `-primary-subtle-hover`, `-primary-text` |
| Status | the same six shapes per tone: `--gamut-{success\|warning\|danger\|info}`, `-{tone}-hover`, `-{tone}-fg`, `-{tone}-subtle`, `-{tone}-subtle-hover`, `-{tone}-text`, plus `--gamut-danger-active` |
| Focus ring | `--gamut-ring-color`, `--gamut-ring-width` (2px), `--gamut-ring-offset` (2px) |
| Overlays & stacking | `--gamut-overlay`, `--gamut-z-popover` (30), `--gamut-z-tooltip` (40), `--gamut-z-overlay` (50), `--gamut-z-toast` (60), `--gamut-opacity-disabled` (0.5) |
| Radius | `--gamut-radius` (the one driver), `-radius-sm`, `-radius-md`, `-radius-lg`, `-radius-full` |
| Elevation | `--gamut-shadow-strength`, `-shadow-color`, `-shadow-sm`, `-shadow-md`, `-shadow-lg` |
| Typeset | `--gamut-font-ui`, `--gamut-font-mono` |
| Fluid type | `--gamut-text-xs` … `--gamut-text-4xl` (8 steps) |
| Fluid space | `--gamut-space-3xs` … `--gamut-space-3xl`, plus `--gamut-space-s-m`, `-space-m-l`, `-space-l-xl` |
| Icons | `--gamut-icon-stroke` (2), `--gamut-icon-tone` |
| Motion | `--gamut-motion-duration-{instant\|quick\|moderate\|slow}`, `--gamut-motion-easing-{standard\|in\|out\|overshoot}` — see [Motion](motion.html) |

A few shapes worth knowing:

- `-primary-active` and `-danger-active` darken the hover step with
  `color-mix(in oklch, … 82%, black)`; interactive hover states use the next
  scale step.
- The ring is an `outline`, not a shadow, because outlines survive
  `forced-colors` mode (see [Accessibility](accessibility.html)).
- Fluid tokens are `clamp()` values interpolating 320→1240px; each obeys
  `max ≤ 2.5 × min`, which guarantees text still grows under 500% browser
  zoom. `--gamut-font-ui` resolves to the self-hosted default face
  (Instrument Sans) with the system stack beneath it.

## How to theme

### 1. Override values, unlayered, on `:root`

```css
:root {
  --gamut-primary: oklch(0.55 0.16 330);
  --gamut-radius: 0.25rem;
}
```

Unlayered declarations beat all layered ones, so this wins against the
`gamut.tokens` layer by cascade design — no specificity tricks, no
`!important`. Override only what you want to change; everything else keeps
its default.

### No flash on load

`theme.set` and `theme.set_brand` remember the visitor's choice. Put two
elements in your document `<head>`, before the stylesheet, and the
remembered mode and brand are on `<html>` before the first paint:

```gleam
html.head([], [
  theme.color_scheme_meta(),
  theme.restore(),
  html.link([attribute.rel("stylesheet"), attribute.href("/gamut.min.css")]),
])
```

Start your model from `theme.saved_mode()` and `theme.saved_brand()` so
the first render agrees. A switch at runtime also turns transitions off
for one frame, so the page changes at once instead of in a wave of color.

### 2. Color mode via `data-theme`

Dark mode is a **primitive-scale swap** (`gamut-scales.css` re-declares the
12 steps per mode), never a second component stylesheet. Without any
attribute, the page follows `prefers-color-scheme`. To force a mode, set
`data-theme="light"` or `data-theme="dark"` **on `<html>`** — theming is a
document-root concern by design: semantic tokens are `var()` chains, and CSS
resolves those at the element where they are *declared*, so a themed wrapper
would swap the primitives but not the semantics built on them.

`src/gamut/theme.gleam` wraps both forms:

```gleam
import gamut/theme

// Server-rendered: emit the attribute on the <html> element.
html.html([theme.mode(theme.Dark)], [...])

// Client-side: apply it at runtime from your update function.
fn update(model, msg) {
  case msg {
    UserToggledDark -> #(model, theme.set(theme.Dark))
    UserChoseSystem -> #(model, theme.follow_system())
    ...
  }
}
```

`theme.mode` takes `theme.Light` or `theme.Dark`; omit the attribute
entirely (or call `theme.follow_system()`) to follow the OS preference.

### 3. Brand presets

A brand preset remaps the accent (brand) primitive scale — semantic token
names never change. Link the preset **after** `gamut.min.css` (or `gamut.css`)
and activate it with `data-brand` on `<html>`:

```html
<html data-brand="tidewater">
  <head>
    <link rel="stylesheet" href="/gamut.min.css" />
    <link rel="stylesheet" href="/brands/tidewater.css" />
  </head>
  ...
</html>
```

From a running app: `theme.set_brand("tidewater")` (empty string clears it).

Two presets ship: `tidewater` (hue 195) and `flare` (hue 350). Generate your
own from your project. No Node tooling is needed:

```sh
gleam run -m gamut/brand -- <kebab-name> <hue 0-359> > priv/static/brands/<kebab-name>.css
```

`gamut/brand.css(name:, hue:)` returns the same stylesheet as a `Result`,
for build scripts.

Pick a hue clear of the status hues — success 150, warning 75, danger 25,
info 250 — so your brand color never reads as a status signal. The generated
file covers the accent scale; a preset may also remap `gray` by extending it.
Each preset declares light and dark variants and composes with both
`data-theme` scopes. In Gleam, activate with `theme.brand("tidewater")`.

### 4. Component tokens

Every component exposes `--gamut-{component}-{property}` override points.
Each is declared on the component's own class, so set it on the component
element itself. On an ancestor it has no effect, because the component's
own declaration wins over an inherited value. Real examples from
`priv/static/components/`:

```css
/* Re-pad every card section at once: .my-card is on the card element. */
.gamut-card.my-card { --gamut-card-padding: var(--gamut-space-l); }

/* Un-danger an alert dialog's accent edge */
.gamut-alert-dialog { --gamut-alert-dialog-accent: transparent; }
```

Others include `--gamut-input-height`, `--gamut-checkbox-box`,
`--gamut-field-gap`, `--gamut-avatar-size`, `--gamut-separator-color`,
`--gamut-tooltip-show-delay`, `--gamut-skeleton-pulse-duration`. Each
component's module documentation lists the tokens it consumes.

### 5. Typed overrides from Gleam

`gamut/tokens` has a constant for every token, typed by the kind of value
it holds, so a length on a color token does not compile. The constants are
generated from the stylesheets, so the module always covers every token.

```gleam
import gamut/tokens

let brand = [
  tokens.set(tokens.primary, tokens.oklch(0.55, 0.16, 330.0)),
  tokens.set(tokens.radius, tokens.rem(0.25)),
]

// Once, in the document head: an unlayered :root rule.
tokens.style_element(":root", brand)

// A component token goes on the component, in its attrs.
input.input(props: input.props(), attrs: [
  tokens.style([tokens.set(tokens.input_height, tokens.rem(3.0))]),
])
```

`tokens.stylesheet(selector, overrides)` returns the same rule as a string,
and `tokens.style(overrides)` returns an inline `style` attribute.

### 6. The `gamut.overrides` layer

The last layer ships empty and is yours: a `@layer gamut.overrides` block in
your stylesheet beats every other gamut layer without touching unlayered
CSS. Use it for rule-level overrides (retiring a component's transition,
restyling a selector); use unlayered `:root` for token values.

## Scoped theming: the decision

`data-theme` and `data-brand` stay on `<html>`. They swap primitive scales,
and the semantic tokens are `var()` chains that resolve where they are
declared, on `:root`. A one-attribute dark subtree would need gamut to
re-declare every semantic chain at every scope. That doubles the token CSS,
and wrapper-level declarations would beat your unlayered `:root`
overrides, which breaks the first rule of this page.

What does work in a subtree is setting **semantic token values**
directly. Components read them by inheritance, so a wrapper with
`tokens.style([...])` re-themes everything inside it:

```gleam
html.footer(
  [
    tokens.style([
      tokens.set(tokens.surface, tokens.hex("1b1d22")),
      tokens.set(tokens.text, tokens.hex("f2f2f4")),
      tokens.set(tokens.border, tokens.hex("3a3d45")),
    ]),
  ],
  footer_content,
)
```

Derived tokens are resolved on `:root` too. If you change `primary` in a
subtree, also set `primary_hover` and `primary_active` there, or they keep
the root values.

## What is semver'd

Token **names** and the **layer order** are public API: removing, renaming,
or reordering either is a breaking change. Token **values** are defaults —
override any of them, at any scope, and they stay yours across upgrades.
