# warm-tooltips

A group of tooltip triggers (toolbar, icon rail) that share a warm state: the first tooltip
waits, the next ones appear almost instantly while you hop between triggers, and after a pause
they wait again.

## What

One delay for "I'm exploring this toolbar" and another for "I brushed past a button". The
first tooltip shows after `TIP_DELAY_MS`. From then on, any trigger in the group shows its
tooltip after `TIP_WARM_MS`. After `TIP_COOL_MS` away from every trigger, the group goes cold.

## Why

A fixed delay forces a choice between two bad options. Short, and tooltips flash while the
pointer crosses the toolbar on its way somewhere else. Long, and reading the toolbar one button
at a time costs half a second per button. Warm switching gives both: patience for the first
tooltip, speed for the rest. Same idea as the flyout warm switch (see `sidebar-flyout`).

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- **Radix Tooltip**: `Tooltip.Provider` with `delayDuration` (warm-up) and
  `skipDelayDuration` (how long the next tooltip stays instant).
- **React Aria** `TooltipTrigger`: a global warm-up / cool-down timer shared by all tooltips,
  built in.
- **Floating UI** (React): `FloatingDelayGroup` around tooltips using `useHover` + `useDelayGroup`.
- **Base UI Tooltip**: `Tooltip.Provider` with a shared delay.

Set the library's delays to this entry's constants; check that crossing a non-trigger between
two triggers doesn't restart the warm-up (see Pitfalls).

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `TIP_DELAY_MS` | 450 ms | first tooltip delay |
| `TIP_WARM_MS` | 40 ms | tooltip delay while warm |
| `TIP_COOL_MS` | 700 ms | time away from every trigger before going cold |

Fades: 140 ms in when cold, 80 ms in when warm, 100 ms out (CSS only).

## Behavior

1. Pointer or focus enters a trigger while cold: start a `TIP_DELAY_MS` timer. CSS shows the
   tooltip with the same delay. When the timer fires, the group becomes warm (a tooltip has
   actually been seen).
2. Warm: the container gets `.tips-warm`, which swaps the CSS `transition-delay` to
   `TIP_WARM_MS`. Moving between triggers (the `relatedTarget` is another trigger) changes
   nothing.
3. Leaving to a non-trigger: cancel a pending warm-up; if warm, start the `TIP_COOL_MS` timer.
   Entering any trigger before it fires cancels it.
4. Cool timer fires: remove `.tips-warm`.

The controller remembers which trigger is under the pointer and which holds focus; the group
cools only when neither is on a trigger (focus leaving the toolbar while the pointer still rests
on a button keeps it warm).

The show/hide itself is pure CSS (`:hover`, `:focus-visible`, `transition-delay`). The JS only
decides which delay applies. The constants are pushed to CSS custom properties so there is one
source of truth.

## Keyboard & touch

- `focusin`/`focusout` feed the same state, and `:focus-visible` shows the tooltip, so
  tabbing through the toolbar warms up the same way. (Addition: the original was hover-only.)
- Esc hides the visible tooltip (`.tips-dismissed`) until the pointer or focus reaches another
  trigger (WCAG 1.4.13: dismissible without moving).
- Each trigger keeps an `aria-label`; the tooltip is decoration and is not announced.
- Touch: no hover, no tooltip. Make sure the action is clear without it (label or a long-press
  hint elsewhere).

## Pitfalls

- Warming up on enter instead of on show: crossing the toolbar would make the next tooltip
  instant without the user ever having seen one.
- `pointer-events` on the bubble: tooltips must be `pointer-events: none`, or moving toward the
  next trigger can land on a bubble and fire `pointerout` to a non-trigger.
- Cooling on every `pointerout`: check `relatedTarget` first, or the gap between two buttons
  cools the group.
- Duplicating delays in CSS and JS by hand: they drift. Set the CSS variables from the
  constants.

## Porting notes

- **Radix Tooltip:** this is `Tooltip.Provider` with `delayDuration={450}` and
  `skipDelayDuration={700}`; Radix shows warm tooltips with no delay. Use the provider and keep
  the values instead of porting this code.
- **React without a library:** the controller in a `useEffect` on the toolbar ref, returning
  `destroy`. Keep the CSS approach; don't move show/hide into state.
- Other groups (icon rail, table row actions) get their own container, so their warm state is
  independent.

## Origin

Own pattern: from the user's browser design canvas (tooltips on the toolbar and tab rail),
re-implemented here. The same idea ships as "skip delay" in Radix and in macOS menus.
