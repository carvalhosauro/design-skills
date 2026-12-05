# sidebar-flyout

Hover intent, warm switch and safe triangle together, on a collapsible sidebar whose folders
open a flyout to the side. Open `demo.html` and turn each pattern off to feel what it adds.

## What

- **Hover intent:** a folder opens its flyout only when the pointer slows down and rests on it.
  Sweeping across the sidebar opens nothing.
- **Warm switch:** while one flyout is open, resting on another folder switches faster.
- **Safe triangle:** while a flyout is open, an invisible triangle from the pointer to the
  flyout's near edge keeps it open and stops folders crossed on the way from taking over.

## Why

A hover menu that opens on every `mouseenter` flickers as the pointer crosses the sidebar, and
one that closes on every `mouseleave` makes reaching the list a precision task: the diagonal path
from a folder to its flyout crosses the folders below it. Adding plain delays alone makes it feel
slow. These three together make the menu feel instant when you mean it and invisible when you
don't.

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- **Floating UI** (`@floating-ui/react`): `useHover` with `restMs` (hover intent),
  `handleClose: safePolygon()` (safe triangle), and `FloatingDelayGroup` (warm switch). Vanilla
  `@floating-ui/dom` only positions; the hover logic is React-only, port the core instead.
- **Radix UI / Base UI / React Aria** menus: submenus already ship a pointer grace area (safe
  triangle) and keyboard handling. Use them for dropdown/context menus with submenus.
- **Radix Navigation Menu**: hover-opened top-level navigation with a delay and skip-delay.

Use this entry for the values (`DWELL_MS`, release delay, warm window) and as the checklist for
what the library must still do: click pins, Esc returns focus, touch opens on tap.

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `PASS_SPEED` | 0.5 px/ms | at or above, the pointer is passing through: don't open |
| `DWELL_MS` | 300 ms | slow pointer resting this long on a folder opens its flyout |
| `WARM_DWELL_MS` | 200 ms | dwell while another flyout is already open |
| `AIM_GRACE_MS` | 500 ms | leaving the folder while aiming at the open flyout |
| `LEAVE_MS` | 180 ms | leaving the folder in any other direction |
| `FLYOUT_LEAVE_MS` | 300 ms | leaving the flyout itself |
| `SAFE_RELEASE_MS` | 220 ms | the triangle dissolves after the pointer stops this long |
| `STOP_CLOSE_MS` | 150 ms | pointer stopped outside folder and flyout: close |
| `BACKTRACK_PX` | 1.5 px | moving back (away from the flyout) by more than this drops the triangle |
| `AIM_SLOP_PX` | 12 px | vertical tolerance when projecting the aim line onto the flyout edge |
| `STILL_MS` | 100 ms | no move for this long counts as stopped (speed 0). Port addition. |
| `SAFE_NUDGE_PX` | 4 px | apex sits behind the cursor, so the cursor stays inside while level with the flyout |

The first ten were tuned by hand in the original design; keep them unless the user asks.

## Behavior

### Hover intent

1. `pointerenter` on a folder: it becomes the candidate; speed resets; dwell timer starts
   (`DWELL_MS`, or `WARM_DWELL_MS` when a flyout is open).
2. `pointermove` on the folder: speed = distance / time between samples. While speed is at or
   above `PASS_SPEED`, the dwell timer restarts (the pointer is still passing).
3. When the timer fires, it checks again: same candidate and speed below `PASS_SPEED` (speed is 0
   when the pointer hasn't moved for `STILL_MS`). Only then the flyout opens.
4. `pointerleave` on the folder: the candidate is dropped. If a flyout is open and no triangle
   is active, a close timer starts: `AIM_GRACE_MS` if the last movement, projected onto the
   flyout's near edge, lands within its height ± `AIM_SLOP_PX`; otherwise `LEAVE_MS`.
5. Entering the flyout cancels any close; leaving it starts `FLYOUT_LEAVE_MS`.

### Warm switch

With a flyout open, the dwell on another folder is `WARM_DWELL_MS` instead of `DWELL_MS`. Going
cold happens naturally when everything closes. Tooltips have their own version: see
`warm-tooltips`.

### Safe triangle

1. On every `pointermove` (window-level) while a flyout is open, unpinned, and the pointer is
   left of the flyout: if the pointer moved toward the flyout (dx > 0.3), place the triangle with
   its apex at the pointer (minus `SAFE_NUDGE_PX`) and its base on the flyout's near edge (top
   and bottom corners). Restart the `SAFE_RELEASE_MS` timer.
2. Moving away (dx < −`BACKTRACK_PX`), stopping for `SAFE_RELEASE_MS`, or entering the flyout
   drops the triangle.
3. While the triangle exists it owns the close decision (step 4 above is skipped). When it
   drops with the pointer outside folder and flyout, close after `STOP_CLOSE_MS`. If it drops
   over another folder, that folder becomes the candidate and goes through hover intent.

The triangle is an absolutely positioned, `aria-hidden` element covering the sidebar up to the
flyout's left edge, shaped with `clip-path: polygon(apex, flyoutTopLeft, flyoutBottomLeft)` and
stacked above the sidebar. Being on top is the point: folders under it can't receive
`pointerenter`, so they can't steal hover on the way.

## Keyboard & touch

- Click / Enter / Space on a folder opens instantly and **pins** (no hover timers apply).
  Clicking it again or clicking outside closes.
- ArrowDown on an open folder moves focus into the list; ArrowUp/ArrowDown cycle through items.
- Esc closes and returns focus to the folder.
- Touch has no hover: the click path is the whole interaction.

## Pitfalls

- Checking speed only on enter: a pointer that enters slowly and then rests opens, but one that
  enters fast and then stops never would. Check at fire time.
- `mousemove` doesn't fire when the pointer stands still, so the last measured speed is stale.
  Treat "no move for `STILL_MS`" as zero.
- Closing on `pointerleave` of the folder while the triangle is active: the pointer always leaves
  the folder on the way to the flyout. Let the triangle decide.
- Triangle over the whole viewport: it would eat clicks in the content area. Limit it to the
  sidebar, up to the flyout edge.
- Overlay that can't be hit: the triangle must be a real, hit-testable element above the
  folders. `pointer-events: none` (or drawing it on a canvas behind) lets folders take hover.
- Arming a close when the triangle drops over another folder: that close cancels the dwell the
  folder just started. Hand off to the folder and let hover intent decide.
- Flyout running off the bottom of the window: clamp its top so the whole list stays visible.
- Forgetting the release: a triangle that never dissolves makes the sidebar dead while a flyout
  is open.
- Animating the flyout from its center: grow it from the folder (`transform-origin` at the
  folder's vertical center on the left edge).

## Porting notes

- **React:** keep the controller as a plain object in a `useRef` (or a custom hook returning
  handlers); timers in refs, cleared on unmount. Listen to `pointermove` on `window` in an
  effect. Render the triangle as a portal sibling of the flyout; update its `clip-path` through
  a ref (not state) to avoid a render per move.
- **Vue/Svelte:** same split: the controller is framework-free, views implement `open`,
  `close`, `drawSafe`, `flyoutRect`, `folderAt`.
- The demo's collapsed/expanded switch lives in the wiring (hover handlers are skipped when
  expanded); the controller itself has no notion of it.
- Radix/Headless UI menus already have some aim logic for submenus; for a sidebar flyout
  (not a menu submenu) this controller is still needed.
- Keep `showSafeArea` in prototypes so the user can see the triangle.

## Origin

Own pattern: built and tuned in the user's browser design canvas, re-implemented here in plain
JS. The safe triangle idea is long-standing (Amazon's mega menu "menu aim", Linear's sidebar
"safe area").
