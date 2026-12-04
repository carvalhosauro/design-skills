# Motion

Motion here is about **spatial consistency**: the user should always know where something came
from and where it went. Decoration is not the goal.

## Overlays grow from their trigger

A modal, dialog, confirm, or create form scales and fades **out of the element that was clicked**
(set `transform-origin` to the trigger's position) and shrinks back into it on close.

- Why: an overlay that appears from nowhere breaks the user's sense of place; growing from the
  button says "this is what that button opened".
- Do: "New ingredient" button → modal grows from that button; Cancel → it shrinks back into it.
- Don't: centered modal that pops in with a generic fade, unrelated to what was clicked.

## Asymmetric timing

| | Duration | Easing |
|---|---|---|
| Open / enter | 200–280 ms | ease-out |
| Close / exit | 120–180 ms | ease-in |

- Close is always faster than open. Open is never instant.
- Why: an open that is too fast reads as a glitch (a disclosure opened "too fast" was flagged
  while its close was fine); a slow close makes the UI feel sticky.
- Honor `prefers-reduced-motion: reduce`: keep opacity changes, drop movement and scale.

## Enter with fade + ease; no gimmicks

Entrances are a fade plus a short ease (translate or scale). Skip multi-stage shapes.

- Don't: a bulk-action bar that first appears as a circle and then morphs into a pill. It was
  rejected: "only the fade + ease is good".

## No size jumps

Whenever content changes size, animate width/height (or use a layout animation).

- Do: the bulk bar going from "1 selected" to "2 selected" eases its width.
- Do: switching a mode (e.g. how a cost is computed) cross-fades and animates the height between
  the two forms.
- Do: expandables ("How we calculate") animate open and closed.
- Don't: a component that widens "abruptly" when its label grows.

## Directional navigation

Going deeper moves right; going back moves left.

- Do: a list row shows a `>` chevron at its end on hover; clicking slides the detail page in from
  the right, "as if opening the details".
- Don't: open details in a side preview panel when a full detail page exists.

## Floating action island

Bulk actions appear as a floating pill at the bottom center when rows are selected, entering with
fade + ease and leaving faster. Its menus open upward (see overlays.md).
