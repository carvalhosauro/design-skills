# popover-picker

A searchable picker popover combining **grow from trigger**, **flip**, **asymmetric timing**
and **quick-create**, with full keyboard support.

## What

- **Grow from trigger:** the popover scales out of the button that opened it
  (`transform-origin` on the trigger's edge) and shrinks back into it.
- **Flip:** it opens below by default, above when there isn't room below and there's more above,
  and always above from a bottom bar.
- **Asymmetric timing:** opens in `OPEN_MS` with ease-out, closes faster in `CLOSE_MS` with
  ease-in.
- **Quick-create:** typing a name that doesn't exist adds a last option, "Create '<query>'",
  reachable with the arrows like any other.

## Why

A popover that appears from nowhere loses the link to what opened it; one that opens off-screen
from a bottom bar is broken. Closing slowly makes the UI feel laggy after a decision. And a
picker that can't create forces a detour to a settings page in the middle of a task.

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- **Floating UI** (`@floating-ui/dom` or `/react`): `flip()`, `shift()`, `size()` middleware and
  `autoUpdate` for placement that stays attached; read the final placement to set
  `transform-origin`.
- **CSS anchor positioning** (no library) where supported: `position-anchor` plus
  `position-try-fallbacks: flip-block`.
- **Radix Popover + cmdk** (the shadcn/ui Combobox), **Headless UI Combobox**,
  **React Aria ComboBox**, **Downshift**: the list, keyboard and ARIA. Add the Create row and the
  timings from this entry.

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `GAP_PX` | 6 px | space between trigger and popover |
| `EDGE_PX` | 8 px | minimum distance from the viewport edge |
| `OPEN_MS` | 220 ms | grow-in duration (ease-out) |
| `CLOSE_MS` | 150 ms | shrink-out duration (ease-in), faster than open |

## Behavior

1. **Open:** render the options, measure, `placePopover(pop, trigger, { preferTop })`, then add
   `.show`. Focus the search input. The current value is the active option.
2. **Placement:** space below vs above the trigger; flip to top when it doesn't fit below and top
   has more room, or when `preferTop` (bottom bars). Clamp left/top to `EDGE_PX`. Set
   `transform-origin` to the trigger's center x on the edge facing it.
3. **Options:** `pickerOptions(items, query)` returns matches plus `{ create }` when the query
   has no exact match.
4. **Keyboard:** ArrowUp/Down wrap through all options, Create included; Home/End jump; Enter
   chooses; Esc closes and returns focus to the trigger. The input keeps focus and points at the
   active option with `aria-activedescendant`.
5. **Close:** click outside or Tab closes without stealing focus back; choosing or Esc returns
   focus. Opening another trigger closes the first. Remove `.show`; the CSS uses the shorter,
   ease-in transition on the way out.
6. **Stay attached:** re-place after every re-render (typing changes the height, and a flipped
   popover anchored by its top would drift away), on resize and on scroll.

All of this lives in `createPicker` (PATTERN CORE); the DEMO only renders options and triggers.

## Keyboard & touch

As above. Touch: tapping the trigger opens, tapping an option chooses, tapping outside closes.
The option list scrolls vertically only.

## Pitfalls

- Measuring the popover's height while it's `display: none` gives 0: keep it rendered
  (`visibility: hidden`) and measure after filling it.
- `transform-origin` at the center: it "pops" instead of growing from the button.
- Create row reachable only by mouse, or shown even when the exact name exists.
- Horizontal scroll inside the list: truncate with ellipsis instead.
- No room on either side (short window, bottom bar): cap the popover's height to the room on
  the chosen side and let the list scroll; never let it cover the trigger.
- Flipping by checking only "fits below?": compare with the room above, or it flips into an even
  smaller space.
- Re-placing only on open: filtering shrinks the list and a flipped popover detaches from its
  trigger. Re-place on every render, resize and scroll.
- Two triggers sharing one popover: close the first before opening the second, or both stay
  `aria-expanded="true"`.
- Rendering the typed query with `innerHTML` (the Create row): escape it.

## Porting notes

- **Floating UI / Radix Popover:** use their `flip` + `shift` middleware and read the resolved
  side to set `transform-origin` (Radix exposes `--radix-popover-content-transform-origin`).
  Keep the durations and the Create option logic.
- **cmdk / Combobox libraries:** add the Create item as the last `CommandItem` when there's no
  exact match.
- Keep `OPEN_MS`/`CLOSE_MS` as tokens shared by every overlay.

## Origin

Own pattern: the user's house rules (ui-taste `overlays.md`, `motion.md`), seen in their
validation prototypes, re-implemented here.
