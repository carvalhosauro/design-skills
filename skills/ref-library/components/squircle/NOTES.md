# squircle

G2 corners ("squircle", continuous corners) instead of G1 `border-radius` arcs, plus
concentric corners for nested surfaces.

## What

- **G1** (`border-radius`): a straight edge meets a circular arc. Curvature jumps from 0 to
  1/r at the tangent point, and the eye catches the break.
- **G2** (squircle): the curve starts earlier, at `(1 + smoothing) × radius` from the corner,
  with zero curvature, and eases into the arc. Same radius, softer and more "solid" shape.
- **Concentric corners:** a surface inside another uses inner radius = outer radius − padding,
  so the gap between the two curves stays even.

## Why

Large radii on cards, sheets, avatars and app icons look slightly "pinched" with plain arcs.
Continuous corners read as one smooth object. The comparison board in the user's design canvas
puts both side by side and overlays them so the difference is visible.

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- **CSS** `corner-shape` (no library): native where supported. Use the radius × (1 + s) and
  `superellipse(k)` conversion from this entry, not plain `corner-shape: squircle`.
- **figma-squircle**: `getSvgPath()` builds the same Figma path for any framework (SVG,
  canvas, clip-path).
- **@squircle-js/react**: a `<Squircle cornerRadius cornerSmoothing>` component (clip-path
  from figma-squircle).
- **React Native:** `react-native-figma-squircle`. **iOS:** SwiftUI
  `RoundedRectangle(cornerRadius:, style: .continuous)`.

Both libraries clip with `clip-path`: the pitfalls about outer shadows and borders still apply.

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `SMOOTHING` | 0.6 | corner smoothing: 0 = border-radius arc, 0.6 ≈ the iOS continuous corner |

The radius comes from the design system (`border-radius` on the element). The squircle
changes the shape, not the token.

## Behavior

1. **Native first:** where `CSS.supports('corner-shape', 'squircle')`, use
   `corner-shape: superellipse(k)` with the radius scaled to `(1 + smoothing) × r`
   (`nativeCorner`). Figma's corner spreads over that distance and keeps G1's arc at the
   diagonal, so `k` is the exponent that passes through the same diagonal point:
   `k = log2(ln 2 / −ln(1 − (1 − 1/√2) / (1 + s)))`, ≈ 1.78 for s = 0.6. The result deviates
   from Figma's curve by at most ~1.7% of r (under 1 px at usual radii). When the radius has no
   room for the spread, smoothing shrinks exactly as in `cornerParams`. Borders, shadows,
   outlines and backgrounds all follow the shape.
2. **Fallback:** build an SVG path with `squirclePath(0, 0, w, h, radius, SMOOTHING)` and set it
   as `clip-path: path("…")`. A `ResizeObserver` redraws it when the element's size changes.
3. **Geometry** (`cornerParams`): Figma's construction. Each corner is bezier → circular arc →
   bezier; smoothing shortens the arc and lengthens the bezier lead-ins. The radius is clamped
   to half the shorter side (`budget`), and smoothing shrinks when there's no room for the
   lead-in, so small elements degrade to plain rounded corners instead of breaking.
4. **Concentric:** `inner radius = calc(outer radius − padding)`; apply the squircle to both.

## Keyboard & touch

Shape only; no interaction. Focus outlines follow `corner-shape` natively. With the clip-path
fallback, an outline drawn outside the box gets clipped: use an inset `box-shadow` ring or an
outline on a wrapper.

## Pitfalls

- **`clip-path` clips everything outside the path:** box-shadow, outline, borders drawn
  outside. Put the shadow on a wrapper (`filter: drop-shadow(...)` on the parent) or prefer the
  native path.
- **`corner-shape: squircle` on the design radius is not Figma's smoothing.** It's
  `superellipse(2)` over r: a much squarer corner (about half as deep at the diagonal). Next to a
  clip-path fallback, the same component changes shape between browsers. Convert with
  `nativeCorner` so both paths draw one shape.
- **Expecting a dramatic change:** Figma smoothing at the same radius is subtle by design (the
  arc at the diagonal is unchanged; only the lead-in is longer). It shows on large radii and on
  big surfaces (cards, sheets, app icons), not on 8 px buttons.
- **Testing the shape with hit tests:** browsers hit-test `corner-shape` with the plain radius.
  Compare pixels.
- **Fallback sizing:** read the size with `offsetWidth/offsetHeight`, not
  `getBoundingClientRect` (ancestor transforms such as a popover's scale-in would shrink the
  path permanently), resolve `%` radii against the element (a 50% avatar is not 50 px), and
  re-read the radius on each redraw.
- **Radius bigger than half the side:** clamp (done in `cornerParams`), or pills turn into
  broken shapes.
- **Only the outer surface rounded:** a card with a G2 outer and an inner image at the same
  radius looks off-center. Use concentric radii.
- **Redrawing the path on every frame during an animation** is costly; prefer native, or
  animate a wrapper's transform instead of the element's size.

## Porting notes

- **CSS-only projects:** behind `@supports (corner-shape: squircle)`, set
  `border-radius: calc(r × 1.6)` and `corner-shape: superellipse(1.78)` (smoothing 0.6); leave
  the plain `border-radius` as the fallback.
- **React:** a `useSquircle(ref, { smoothing })` hook wrapping `applySquircle` in an effect,
  returning its cleanup. The `figma-squircle` package implements the same geometry if adding a
  dependency is fine.
- **Design tokens:** keep radii as they are; add one `corner-smoothing` token (0.6) and the
  concentric rule for nested surfaces.
- Canvases and SVG icons can call `squirclePath` directly.

## Origin

Own reference: the user's design canvas compares G1 and G2 corners with adjustable radius and
smoothing. The geometry is Figma's published corner-smoothing construction ("Desperately
seeking squircles"), re-implemented here.
