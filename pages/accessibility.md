# Accessibility

gamut's floor is **WCAG 2.2 AA** — a design floor, not a checklist bolted
on at the end. Two commitments make that concrete: contrast passes *by
construction* (the generated scales are tuned so semantic pairs pass before
any component is written, and a CI gate recomputes the ratios), and
**WAI-ARIA APG keyboard contracts are the only behavior** — where the APG
defines a pattern, the component implements it and its module doc cites it;
where the platform is already accessible (a plain text input), gamut adds
no ARIA at all and lets it be.

## Every component, and its pattern

Drawn from the module docstrings in `src/gamut/ui/`:

| Component | Basis | Notes |
|---|---|---|
| `accordion` | APG Accordion | Controlled; native header buttons in headings, `aria-expanded`/`aria-controls`, panels as labelled regions. The pattern defines no arrow-key behavior — arrows keep page semantics. |
| `alert` | APG Alert | Static region, no role emitted; pass `attribute.role("alert")` in `attrs` when the message appears dynamically. Never captures focus or auto-dismisses (WCAG 2.2.1 / 2.2.3). |
| `alert_dialog` | APG Alert Dialog example | Built on the dialog core; `role="alertdialog"`, labelled *and* described. Least destructive action first, never a pre-selected destructive default. |
| `avatar` | No APG pattern | `img` with `alt` (empty when the name is adjacent); initials fallback is `role="img"` + `aria-label`, never blank. |
| `badge` | No APG pattern | Static chip: the text carries the status, the tone only reinforces it. An interactive chip is a button, not a badge. |
| `breadcrumb` | APG Breadcrumb | `nav` landmark with `aria-label` (default `"Breadcrumb"`), current page marked `aria-current="page"`. |
| `button` | Native `<button>` | Semantics and Enter/Space activation come from the platform; typed variants compile-time the rest. |
| `card` | No APG pattern | A grouping, not a widget: give the header a real heading; interactivity belongs to an element inside. |
| `checkbox` | APG Checkbox (dual-state) | Native `input[type=checkbox]`, so Space toggling is native. |
| `combobox` | APG Combobox (list autocomplete) | Focus stays in the input; `aria-autocomplete="list"`, `aria-activedescendant` on the highlighted suggestion. Enter with nothing highlighted is left to the form; Escape closes, then clears. An empty result is a `status`, not an empty listbox. |
| `command_palette` | APG Combobox in a modal Dialog | The dialog core traps focus; the input is a `combobox` whose grouped listbox is always shown. Meta/Ctrl+K opens it from anywhere. |
| `context_menu` | APG Menu | One `contextmenu` listener covers right click, Shift+F10, and the Menu key. The target is a focusable, named region; the menu is the dropdown menu's. |
| `collapsible` | APG Disclosure | Native disclosure button with `aria-expanded`/`aria-controls`; closed content is `visibility: hidden` — out of the tab order and the a11y tree. |
| `dropdown_menu` | APG Menu Button | `aria-haspopup="menu"` trigger; `role="menu"` of `menuitem` buttons with roving focus. `on_key` handles Enter/Space/arrows (open), arrows/Home/End (rove), Escape (close, focus back), Tab (close), and prevents default only for those keys. |
| `date_picker` | APG Date Picker Dialog | A `grid` of day buttons with one roving tab stop, a live month heading, `aria-selected` on the chosen day, `aria-current="date"` on today. Every string and the week start are props. |
| `dialog` | APG Dialog (Modal) | Controlled; `trap`/`release` effects own focus movement, Tab cycling, and scroll lock; `aria-modal`, labelled by its title. |
| `field` | APG *Names and Descriptions* practice | `label[for]` names the control; help/error referenced with `aria-describedby`; `aria-invalid` on error. |
| `floating` | — | The positioning engine, not a widget. Panels flip at the viewport edge (CSS anchor positioning); `dismiss` adds light dismiss without moving focus. |
| `hover_card` | Tooltip timing, WCAG 1.4.13 | CSS-only, shown on hover and focus after a delay token, hoverable. A preview only: hidden from assistive technology, nothing interactive inside. |
| `input` | Native `<input>` | The APG has no widget pattern for a plain text box — the native control is the accessible baseline. |
| `kbd` | Native `<kbd>` | Semantics from the element; no ARIA added. |
| `label` | Native `<label>` | Names its control through `for`. The required mark is `aria-hidden`; the control's `required` attribute is what is announced. |
| `navigation_menu` | APG Disclosure Navigation Menu | A labelled `nav`; sections are disclosure buttons, links stay links (not an ARIA menu). Escape closes and returns focus. |
| `pagination` | Landmark guidance (no APG pattern) | A labelled `nav` of links, `aria-current="page"` on the current page; the disabled ends are text, not links. Labels are props, for translation. |
| `popover` | APG Disclosure + non-modal dialog | Trigger has `aria-expanded`, `aria-controls`, `aria-haspopup="dialog"`; the panel is a labelled non-modal dialog. Escape closes and returns focus; outside presses dismiss without moving focus. |
| `progress` | `role="progressbar"` | Per the WAI-ARIA guidance the APG Meter pattern points to; requires an accessible name; `Indeterminate` omits `aria-valuenow`. |
| `radio` | APG Radio Group | Native inputs sharing a `name`; `group` renders the fieldset + legend grouping the pattern calls for; arrows are native. |
| `resizable` | APG Window Splitter | A focusable `separator` with `aria-valuenow/min/max` and `aria-controls`. Arrow keys follow the reading direction; Home/End jump to the limits; a 24px pointer target around the thin handle. |
| `scroll_area` | WCAG 2.1.1 | A named, focusable region, so keyboard users can scroll it. Native scrollbars, thin. |
| `select` | APG Select-Only Combobox | Focus stays on the `combobox`; `aria-activedescendant` tracks the highlighted option, `aria-selected` marks the chosen one. Inside a `field`, the field's label names it. No type-to-select yet. |
| `separator` | Native `<hr>` / `role="separator"` | Static divider only; the APG window-splitter contract (focusable, arrow keys) is deliberately not taken on. |
| `sheet` | APG Dialog (Modal) | A dialog preset anchored to an edge; the dialog's contract, unchanged. |
| `sidebar` | Landmarks + APG Disclosure | A labelled `aside`; hidden with the `hidden` attribute, so it leaves the tab order. The toggle carries `aria-expanded`/`aria-controls`. Stacks below 48rem. |
| `skeleton` | No APG pattern | `aria-hidden="true"` baked in — announce loading from a parent `role="status"` live region. |
| `spinner` | No APG pattern | `aria-hidden="true"` baked in; same live-region guidance as skeleton. |
| `slider` | APG Slider (native range) | `input[type=range]`: keyboard and value announcements come from the platform. Use `aria-valuetext` when the number alone is unclear. |
| `switch` | APG Switch | Native `input[type=checkbox] role="switch"` — the HTML `checked` attribute, not `aria-checked`, per the pattern. |
| `table` | APG Table | Native `table` with `caption`, `th scope`, and `aria-sort` on sortable headers (a button inside). The scroll wrapper is a focusable region named by the caption. |
| `tabs` | APG Tabs | Controlled; roving `tabindex`, `aria-selected`, panels labelled and focusable; `tabs.focus` moves DOM focus to the newly selected tab for automatic activation. |
| `textarea` | Native `<textarea>` | Same reasoning as `input`. |
| `toast` | APG Alert / live regions | A labelled region with a polite live list, rendered before content arrives. Danger toasts are `role="alert"`. Toasts never take focus; errors never time out. |
| `toggle` | APG Button (toggle variant) | A native button with `aria-pressed`; the label never changes with the state. |
| `toggle_group` | APG Button (toggle variant) | Native buttons with `aria-pressed`; pressed styling keys off the attribute, so it is CSS-only. |
| `tooltip` | APG Tooltip | CSS-only in v0.1; never focusable, focus stays on the trigger, association via `aria-describedby` is caller-wired. |
| `tone` | — | The shared `Tone` type behind status-colored components; not a component. |

Generated icons are decorative by default (`aria-hidden="true"`); see
[Icons](icons.html).

## What the library guarantees

- **Focus ring.** One global `:focus-visible` rule draws a 2px `outline`
  (never a shadow — outlines survive `forced-colors`) with a 2px offset,
  from the `--gamut-ring-*` tokens. CI holds `--gamut-ring-color` at ≥ 3:1
  against every surface it can appear on.
- **Pointer targets.** Buttons clear 24×24 by their sizes (32–48px). The
  small controls — checkbox, radio, switch — are under the floor on their
  own; their `labeled` variants wrap the control in a `<label>`, which
  enlarges the hit area *and* supplies the accessible name at once.
- **No color-only state.** Tone is always paired: alerts and badges carry
  icons and wording that stand alone, toggle pressed state is exposed via
  `aria-pressed` (an attribute, not a color), and the checkbox tick is a
  visible glyph, not a tint.
- **Live regions.** Decorative indicators (spinner, skeleton) bake
  `aria-hidden` and are never the announcement; guidance is to announce
  from a parent `role="status"` region that exists in the DOM *before* the
  state changes.
- **Contrast by construction + CI.** `tools/check-design.mjs` computes WCAG
  ratios over every semantic text/background pair across light, dark, and
  every brand preset, and fails below 4.5:1 (3:1 for the ring). The same
  gate enforces the zoom-safety bound on fluid tokens (WCAG 1.4.4).

## Honest limitations of v0.1

Read the module docs for the full wording; the gaps:

- **Tooltip: `Escape` dismissal is caller-wired.** v0.1 tooltips are
  CSS-only (`:hover` / `:focus-within`), so there is no script listening
  for `Escape` — hide the bubble from your `update` when the trigger
  reports an Escape keydown, exactly as the module example does. This is
  on the roadmap as overlay behavior grows.
- **Checkbox `indeterminate` is deferred.** It is a DOM property with no
  HTML attribute, so a declarative render cannot reflect it without
  client-only scripting. Deferred until gamut ships a client-effects tier;
  the dual-state pattern is complete today.
- **Dialog exit animations are deferred.** Enter animations use
  `@starting-style` over transform/opacity; on close the panel simply
  unmounts. That passes the motion policy's clarity-if-removed test (see
  [Motion](motion.html)); exit transitions are planned for v0.2.
- **`alert` is static.** It emits no role: `role="alert"` announces
  *dynamically appearing* messages, and a callout present at page load
  gains nothing from it. Pass `attribute.role("alert")` in `attrs` when
  the alert appears in response to an event.

## Extending it

The wiring recipe for anything form-shaped is `gamut/ui/field`: give it
one `id` plus label, help, and error content, and it hands your control its
`id`, the `aria-describedby` references, and `aria-invalid` — the APG
names-and-descriptions practice in one call:

```gleam
field.field(
  props: field.props(),
  attrs: [],
  id: "email",
  label: [html.text("Email")],
  help: [html.text("We only use it to sign you in.")],
  error: option.Some([html.text("That address has no @.")]),
  control: fn(attrs) { input.input(input.props(), attrs) },
)
```

The control is a callback, so any gamut control (or a raw element) plugs
in and is wired for free. For overlays, the dialog module's `trap`/`release`
effects own the focus contract; your `update` owns what opening and closing
mean. The token vocabulary those components read is covered in
[Theming](theming.html).

## Localization and right-to-left

- **Every built-in string is a prop.** Close buttons, landmark labels,
  placeholders, empty-state text, month and weekday names, and the date
  format all have English defaults that you replace through `props`.
  `test/l10n_test.gleam` keeps the oldest ones honest.
- **Layouts mirror under `dir="rtl"`.** Component CSS uses logical
  properties (`inset-inline-start`, `margin-inline-end`, …). A CI gate in
  `tools/check-design.mjs` fails any physical `left`/`right` declaration
  that does not carry an `rtl-ok` note saying why it must stay physical
  (a sheet that names a physical side, a symmetric chevron).
- **Keyboard contracts follow the reading direction** where the APG asks
  for it: the window splitter's arrows, the switch knob, and the month
  arrows all mirror. Set `dir` on `<html>`, like the theme attributes.
- The showcase has an LTR/RTL toggle in its header for a visual check.
