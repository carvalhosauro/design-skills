# Named patterns

Short names for patterns I ask for often. When I say a name, build the pattern as described here
without asking me to explain it. When you build one of these on your own, use the name in your
hand-over so we share the vocabulary.

| Name | What it is | Details |
|---|---|---|
| **Hover intent** | A hover-opened menu/flyout opens only when the pointer slows down and dwells on the trigger; a fast pass does nothing. | below |
| **Warm switch** | Once one hover menu is open, its siblings open faster (no full dwell) until all are closed. | below |
| **Safe triangle** (menu aim, pointer grace area) | While the pointer travels from the trigger to the open submenu, an invisible triangle keeps the submenu open and stops items crossed on the way from stealing hover. | below |
| **Grow from trigger** | Overlay scales/fades out of the element that opened it and shrinks back into it. | motion.md |
| **Asymmetric timing** | Close faster than open (open 200–280 ms ease-out, close 120–180 ms ease-in). | motion.md |
| **Undo toast** | Every action ends in a toast; reversible ones carry Undo. | feedback.md |
| **Change highlight** | Values an action changed flash briefly. | feedback.md |
| **Inline confirm** | Destructive control turns into its own confirm state, then Undo toast. | feedback.md |
| **Flip** | Popover opens upward when there's no room below; always upward from a bottom bar. | overlays.md |
| **Quick-create** | Picker ends with "Create '<query>'". | overlays.md |
| **Floating island** | Bulk actions in a pill floating at the bottom center. | motion.md, overlays.md |
| **Editable at rest** | Editable value shows container + pencil before hover; container reacts on hover. | affordance.md |
| **Sibling switcher** | Chevron by the title opens a searchable list of sibling items (GitHub-style). | affordance.md |
| **Hover reveal** | Legends and captions shown on hover/expand, not permanently. | density.md |
| **Concentric corners** | Inner radius = outer radius − padding. | consistency.md |

## Hover intent

Decide to open from pointer **speed** and **dwell**, not from `mouseenter`:

- Track pointer speed on `pointermove`. Above **~0.5 px/ms** the user is passing through: don't
  open.
- Open after the pointer stays on the trigger, slow, for **~300 ms**.
- **Click opens immediately and pins** the menu until a click outside. This is also the keyboard
  and touch path (no hover there); Enter/Space on a focused trigger does the same.
- Leaving the trigger *and* the menu closes it after **~300 ms** grace (forgives a slip).

Why: a folder rail that opened every folder the cursor crossed felt jumpy; "an algorithm based on
mouse speed and dwell time" was asked for.

## Warm switch

While any menu in the group is open, a sibling opens after **~200 ms** instead of the full dwell.
After everything closes, the next open needs the full dwell again.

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

## Where the flyout goes

- Compact/collapsed sidebar: nested content opens as a **flyout to the side** (hover intent +
  safe triangle). The rail never changes height while hovering.
- Expanded sidebar: the same item **expands vertically in place** (accordion).
