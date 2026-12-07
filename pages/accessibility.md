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
| `combobox` | APG Combobox (list autocomplete) | Focus stays in the input; `aria-autocomplete="list"`, `aria-activedescendant` on the highlighted suggestion. Enter with nothing highlighted is left to the form; Escape closes, then clears; Tab closes and moves on. An empty result is a `status`, not an empty listbox. |
| `command_palette` | APG Combobox in a modal Dialog | The dialog core traps focus; the input is a `combobox` whose grouped listbox is shown whenever commands match (and collapses to `role="status"` when empty). Meta/Ctrl+K opens it from anywhere. |
| `context_menu` | APG Menu | One `contextmenu` listener covers right click, Shift+F10, and the Menu key. The target is a focusable, named region; the menu is the dropdown menu's, kept inside the viewport. |
| `collapsible` | APG Disclosure | Native disclosure button with `aria-expanded`/`aria-controls`; closed content is `visibility: hidden` — out of the tab order and the a11y tree. |
| `dropdown_menu` | APG Menu Button | `aria-haspopup="menu"` trigger; `role="menu"` of `menuitem` buttons with roving focus. `on_key` handles Enter/Space/arrows (open), arrows/Home/End (rove), Escape (close, focus back), Tab (close), printable characters (move to the item that starts with them), and prevents default only for those keys. |
| `date_picker` | APG Date Picker Dialog | A `grid` of day buttons with one roving tab stop, a live month heading, `aria-selected` on the chosen day, `aria-current="date"` on today. Every string and the week start are props. `Escape` returns focus to the button; a press or focus outside closes the popup and leaves focus where it went. |
| `dialog` | APG Dialog (Modal) | Controlled; `trap`/`release` effects own focus movement, Tab cycling, and scroll lock; `aria-modal`, labelled by its title. |
| `field` | APG *Names and Descriptions* practice | `label[for]` names the control; help/error referenced with `aria-describedby`; `aria-invalid` on error. |
| `floating` | — | The positioning engine, not a widget. Panels flip at the viewport edge (CSS anchor positioning); `dismiss` adds light dismiss without moving focus. |
| `hover_card` | Tooltip timing, WCAG 1.4.13 | CSS-only, shown on hover and focus after a delay token, hoverable. A preview only, nothing interactive inside: out of the accessibility tree while hidden, exposed while shown. `Escape` hides it through the `dismissed` prop. |
| `input` | Native `<input>` | The APG has no widget pattern for a plain text box — the native control is the accessible baseline. |
| `kbd` | Native `<kbd>` | Semantics from the element; no ARIA added. |
| `label` | Native `<label>` | Names its control through `for`. The required mark is `aria-hidden`; the control's `required` attribute is what is announced. |
| `navigation_menu` | APG Disclosure Navigation Menu | A labelled `nav`; sections are disclosure buttons, links stay links (not an ARIA menu). Escape closes and returns focus. |
| `pagination` | Landmark guidance (no APG pattern) | A labelled `nav` of links, `aria-current="page"` on the current page; disabled ends render as `role="link"` with `aria-disabled="true"` (no `href`). Labels are props, for translation. |
| `popover` | APG Disclosure + non-modal dialog | Trigger has `aria-expanded`, `aria-controls`, `aria-haspopup="dialog"`; the panel is a labelled non-modal dialog. Escape closes and returns focus; outside presses dismiss without moving focus. |
| `progress` | `role="progressbar"` | Per the WAI-ARIA guidance the APG Meter pattern points to; requires an accessible name; `Indeterminate` omits `aria-valuenow`. |
| `radio` | APG Radio Group | Native inputs sharing a `name`; `group` renders the fieldset + legend grouping the pattern calls for; arrows are native. |
| `resizable` | APG Window Splitter | A focusable `separator` with `aria-valuenow/min/max` and `aria-controls`. Arrow keys step the size; Home/End jump to the limits; a 24px pointer target around the thin handle. |
| `scroll_area` | WCAG 2.1.1 | A named, focusable region, so keyboard users can scroll it. Native scrollbars, thin. |
| `select` | APG Select-Only Combobox | Focus stays on the `combobox`; `aria-activedescendant` tracks the highlighted option, `aria-selected` marks the chosen one. Inside a `field`, the field's label names it and the listbox. Typing moves to the option that starts with the typed characters. |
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
| `toast` | APG Alert / live regions | A labelled region with a polite live list, rendered before content arrives. Danger toasts are `role="alert"`. Toasts never take focus; errors never time out; other timers wait while the pointer or focus is on the region. Dismissing from the keyboard moves focus to the next toast, or back to where it was. |
| `toggle` | APG Button (toggle variant) | A native button with `aria-pressed`; the label never changes with the state. |
| `toggle_group` | APG Button (toggle variant) | Native buttons with `aria-pressed`; pressed styling keys off the attribute, so it is CSS-only. |
| `tooltip` | APG Tooltip | CSS-only in v0.1; never focusable, focus stays on the trigger, association via `aria-describedby` is caller-wired. |
| `tone` | — | The shared `Tone` type behind status-colored components; not a component. |

Generated icons are decorative by default (`aria-hidden="true"`); see
[Icons](icons.html).

## Screen-reader expectations for composite widgets

Exact wording and verbosity vary by screen reader and browser. These are the
contract points a manual screen-reader pass should verify; they are also the
states the browser tests keep in the DOM:

| Widget | Announcement contract | Focus contract |
|---|---|---|
| Combobox | The input keeps its field label, expanded state, and active option through `aria-activedescendant` (`aria-selected="true"` marks the active suggestion per APG; the committed checkmark is visual). Empty results render as `role="status"`. | Focus stays in the input while arrows move the active option. Escape closes, then clears; Tab closes and leaves normally. |
| Command palette | Modal `dialog` labelled by its title; search input exposes `combobox` expanded state and `aria-activedescendant` when commands match, collapsing to `role="status"` when empty. | Focus enters the search input on open, cycles inside while open, and returns to the invoking control on Escape or after running a command. |
| Select | The trigger is named by its field label, with expanded state and the active option exposed through `aria-activedescendant`; the chosen option carries `aria-selected`. | Focus stays on the trigger while the list is roved. Enter/Space open or choose; Tab chooses the highlighted option, closes, and moves on; Escape closes without choosing. |
| Date picker | The trigger is named by its field label, expanded state, and any field description/invalid state. Day buttons expose the full formatted date, selected day, and today's date. | One day button is the grid tab stop. Grid keys move focus; choosing or pressing Escape returns focus to the trigger; pressing or focusing outside dismisses without pulling focus back. |
| Popover | The trigger exposes `aria-haspopup="dialog"`, `aria-expanded`, and `aria-controls`; the panel is a labelled non-modal `dialog`. | Focus is not trapped. Escape closes and returns focus to the trigger; pressing or focusing outside dismisses without moving focus. |
| Dropdown menu | The trigger exposes `aria-haspopup="menu"` and expanded state; menu items are buttons with `menuitem` semantics and stable names. | Opening moves focus into the menu. Arrows/Home/End and typeahead rove; Escape closes and returns focus; Tab closes without trapping. |
| Context menu | The target is a focusable, named `role="region"` opened via right-click, Shift+F10, or the Menu key; the menu exposes `role="menu"` and `menuitem` buttons. | Opening moves focus into the menu. Arrows/Home/End and typeahead rove; Escape closes and returns focus to the target; Tab closes without trapping. |
| Dialog, alert dialog, sheet | The dialog is labelled by its title; alert dialogs are also described. `aria-modal` marks the modal boundary. | Focus enters the dialog on open, cycles inside while open, and returns to the invoking control on close. |
| Navigation menu | The landmark label, disclosure-button expanded state, links, and current page are exposed without turning links into menuitems. | Disclosure buttons open panels. Escape closes and returns focus to the section button; Tab moves through links normally. |
| Tabs | Each tab exposes its selected state and controlled panel; the panel is labelled by its tab. | Arrow keys rove focus and selection follows focus; Home/End jump to the ends. |
| Table | The caption names the table, headers keep their scopes, and sortable columns expose `aria-sort`. | Sorting is a real button inside the header; the scroll wrapper carries `tabindex="0"` so keyboard users can always reach and scroll wide tables. |
| Toast | New non-error toasts and collapsed repeat updates (`aria-relevant="additions text"`) are announced politely; danger toasts are assertive alerts. Tone icons are decorative. | Toasts never steal focus. Dismissing one from the keyboard moves focus to the next dismiss button or back to the prior context. |
| Resizable splitter | The separator exposes its name, current/min/max values, and controlled panes. | Arrow keys resize; Home/End jump to the limits. |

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
- **Control edges at 3:1.** Inputs, selects, outline buttons, checkboxes,
  radios, toggles and the switch's off track are drawn with
  `--gamut-border-control`, which CI holds at ≥ 3:1 against every
  background in light and dark (WCAG 1.4.11).
- **Forced colors.** Checked, pressed, selected and current states are
  redrawn in system colors (`Highlight` / `HighlightText`), and the
  switch, progress and skeleton keep a visible outline, so state
  survives Windows High Contrast.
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

- **Tooltip and hover card: `Escape` dismissal is caller-wired.** Both are
  CSS-only (`:hover` / `:focus-within`), so there is no script listening
  for `Escape`. Set `dismissed` in their `props` when the trigger reports
  an Escape keydown and clear it when the pointer or focus leaves, exactly
  as the module examples do. The trigger stays mounted and keeps focus.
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

## Localization

Every built-in string is a prop: close buttons, landmark labels,
placeholders, empty-state text, month and weekday names, and the date
format all have English defaults that you replace through `props`.
`test/l10n_test.gleam` keeps the oldest ones honest.
