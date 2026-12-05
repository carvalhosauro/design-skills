# Consistency

"Is this in the project's pattern?" is the most frequent question. Answer it before the user
asks.

## Design system first

Before adding a component, look for it in the project's DS (DS page/artifact, tokens,
`components/ui`, existing screens). Use it as is. If it's missing, build the new one from the DS
tokens and say that you added it.

- Don't: dropdowns styled differently from the rest of the app; a price block whose font, weight
  and size "are totally different from the rest of the page".

## Concentric corners

Nested rounded shapes share a center: **inner radius = outer radius − padding** (floor at 0 or the
DS's smallest radius).

- Why: "a detail I see as adding spatial coherence". Flagged twice on cards holding inputs and an
  image tile.
- Do: card radius 16 px, padding 8 px → inner tile radius 8 px.

## Squircle corners

Prefer continuous (G2) corners on cards, sheets, avatars and buttons, with corner smoothing
**~60%** (Figma's construction). Natively: `corner-shape: superellipse(1.78)` with the radius
× 1.6, which draws Figma's 60% curve and keeps borders and shadows. Plain `corner-shape: squircle`
on the DS radius is a much squarer, different shape. Where `corner-shape` isn't supported, use an
SVG `clip-path` fallback of the same curve (it clips outer shadows and borders: use inset ones).
Apply it to nested surfaces too, with concentric radii. Working code: ref-library → squircle.

- Why: plain border-radius arcs show a visible "break" where the straight edge meets the curve;
  the user compares G1 and G2 corners side by side in their canvas.

## Numbers and money

- `font-variant-numeric: tabular-nums` on every number that sits in a column or changes value.
- `white-space: nowrap` on money and quantities with units ("R$ 268,40/kg", "25 g"); never break
  a value across lines.
- Size steppers, inputs and table columns for realistic values, including the longest
  (a stepper showing "25 g" broke because it was too narrow).

## Icons

- Icons are optically centered in their containers (check circular buttons and lines with an
  icon + text).
- Every brand/channel the product supports has its icon, and none is missing from a set (a
  missing Instagram icon and a missing Messenger channel were flagged).
- One icon set, per the DS.
