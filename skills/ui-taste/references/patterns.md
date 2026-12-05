# Named patterns

Short names for patterns I ask for often. When I say a name, build the pattern as described here
without asking me to explain it. When you build one of these on your own, use the name in your
hand-over so we share the vocabulary.

**Example** names a working implementation in the `ref-library` skill (`components/<entry>`):
read its NOTES.md first. If NOTES § Libraries lists a library that fits the project's stack
(Sonner for toasts, Floating UI for placement…), use the library, configured with the entry's
constants; otherwise port the demo, keeping the constants.

| Name | What it is | Details | Example |
|---|---|---|---|
| **Hover intent** | A hover-opened menu/flyout opens only when the pointer slows down and dwells on the trigger; a fast pass does nothing. | below | ref-library → sidebar-flyout |
| **Warm switch** | Once one hover menu is open, its siblings open faster (no full dwell) until all are closed. | below | ref-library → sidebar-flyout, warm-tooltips |
| **Safe triangle** (menu aim, pointer grace area) | While the pointer travels from the trigger to the open submenu, an invisible triangle keeps the submenu open and stops items crossed on the way from stealing hover. | below | ref-library → sidebar-flyout |
| **Warm tooltips** | First tooltip waits; the next ones appear almost instantly while the pointer or focus hops between triggers; cools after a pause. | below | ref-library → warm-tooltips |
| **Grow from trigger** | Overlay scales/fades out of the element that opened it and shrinks back into it. | motion.md | ref-library → popover-picker |
| **Asymmetric timing** | Close faster than open (open 200–280 ms ease-out, close 120–180 ms ease-in). | motion.md | ref-library → popover-picker |
| **Undo toast** | Every action ends in a toast; reversible ones carry Undo. | feedback.md | ref-library → undo-toast |
| **Toast stack** | Toasts stack into a deck (newest in front, older ones peek out smaller), fan out on hover, swipe down to dismiss. | feedback.md | ref-library → toast-stack |
| **Status toast** | An async action reports in one toast: "Saving…" → success or error (rolled back). | feedback.md | ref-library → toast-stack, floating-island |
| **Change highlight** | Values an action changed flash briefly. | feedback.md | ref-library → undo-toast |
| **Inline confirm** | Destructive control turns into its own confirm state, then Undo toast. | feedback.md | ref-library → undo-toast |
| **Flip** | Popover opens upward when there's no room below; always upward from a bottom bar. | overlays.md | ref-library → popover-picker |
| **Quick-create** | Picker ends with "Create '<query>'". | overlays.md | ref-library → popover-picker |
| **Floating island** | Bulk actions in a pill floating at the bottom center. | motion.md, overlays.md | ref-library → floating-island |
| **Editable at rest** | Editable value shows container + pencil before hover; container reacts on hover. | affordance.md | ref-library → editable-at-rest |
| **Sibling switcher** | Chevron by the title opens a searchable list of sibling items (GitHub-style). | affordance.md | ref-library → sibling-switcher |
| **Hover reveal** | Legends and captions shown on hover/expand, not permanently. | density.md | |
| **Concentric corners** | Inner radius = outer radius − padding. | consistency.md | ref-library → squircle |
| **Squircle** (continuous corners) | Corners ease into the radius (corner smoothing ~60%) instead of a border-radius arc; native `corner-shape: squircle`, SVG fallback. | consistency.md | ref-library → squircle |

## Hover intent

Decide to open from pointer **speed** and **dwell**, not from `mouseenter`:

- Track pointer speed on `pointermove`. Above **~0.5 px/ms** the user is passing through: don't
  open.
- Open after the pointer stays on the trigger, slow, for **~300 ms**.
- **Click opens immediately and pins** the menu until a click outside. This is also the keyboard
  and touch path (no hover there); Enter/Space on a focused trigger does the same.
- Leaving the trigger: close after **~500 ms** if the pointer is heading toward the open menu
  (its movement, projected onto the menu's near edge, lands within the menu's height ± 12 px),
  otherwise after **~180 ms**. Leaving the menu itself: **~300 ms**. While a safe triangle is
  active, it decides instead.
- Check speed again when the dwell timer fires, not only on enter (a pointer that hasn't moved
  for ~100 ms counts as stopped).

Why: a folder rail that opened every folder the cursor crossed felt jumpy; "an algorithm based on
mouse speed and dwell time" was asked for.

## Warm switch

While any menu in the group is open, a sibling opens after **~200 ms** instead of the full dwell.
After everything closes, the next open needs the full dwell again.

For tooltips, see Warm tooltips below.

## Safe triangle

When a submenu/flyout opens beside its trigger (e.g. a compact rail's folder → list to the right):

1. On each `pointermove`, form a triangle from the **current pointer position** to the **two
   near corners of the open list** (top and bottom of the edge facing the pointer).
2. While the pointer moves inside it, toward the list, keep the list open and **block hover on
   everything underneath** (an invisible overlay over the rail works well), so items crossed on
   the way don't open.
3. Dissolve the triangle when the pointer **stops for ~220 ms** (the item under it then responds
   normally), **moves away** from the list, or **enters** the list.
4. Pointer stopped outside both trigger and list → close after **~150 ms**. Leaving the trigger in
   any direction other than toward the list → close after **~180 ms**; heading toward it → allow
   up to **~500 ms**.
5. A list opened by click is pinned; it doesn't need the triangle.

Add a debug flag (e.g. `showSafeArea`) that paints the triangle translucent, so the behavior can be
tuned by eye. Keep every threshold in named constants.

Why: in compact mode, moving diagonally from a folder to its list crossed other folders and
switched the list away — "it should be based on that triangle algorithm from Linear".

## Warm tooltips

A toolbar's tooltips share one warm state:

- First tooltip after **~450 ms**. The group turns warm once a tooltip has actually shown (not
  on enter, or crossing the toolbar would warm it).
- While warm, every trigger in the group shows its tooltip after **~40 ms**.
- **~700 ms** away from every trigger → cold again. Moving from one trigger straight to another
  never cools.
- Keyboard focus uses the same delays (`:focus-visible`). Tooltips are `pointer-events: none`.

## Where the flyout goes

- Compact/collapsed sidebar: nested content opens as a **flyout to the side** (hover intent +
  safe triangle). The rail never changes height while hovering.
- Expanded sidebar: the same item **expands vertically in place** (accordion).
