# toast-stack

Stacked toasts: a deck at the bottom right that fans out on hover, with status toasts
(success, error, info, loading → result) and swipe to dismiss.

## What

- **Stack:** the newest toast is in front. Older ones sit behind it, each lifted by `GAP_PX`
  and `SCALE_STEP` smaller, so only a sliver of each peeks out above. Only `VISIBLE_TOASTS`
  show; older ones fade out but stay in the stack until their timer ends.
- **Fan out:** hovering (or focusing) the deck spreads every toast to its real height with
  `GAP_PX` between them. Leaving collapses it again.
- **Status:** each toast has a type with an icon: success, error, info, loading (a spinner,
  no timer). `promise(p, { loading, success, error })` shows one toast that follows the promise.
- **Dismiss:** timer, close button, action button, Esc on a focused toast, or a swipe down.

## Why

A plain list of toasts grows up the screen and covers the work. A deck takes the space of one
toast and still shows that more happened. Status toasts answer "did it work?" for anything
that runs in the background (save, bulk action, upload) without blocking the screen.

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- **Sonner** (React): `<Toaster />`, `toast()`, `toast.success/error/loading`,
  `toast.promise()`. This entry re-implements its behavior; in a React app, use Sonner.
- Ports with the same API and look: **vue-sonner** (Vue), **svelte-sonner** (Svelte),
  **solid-sonner** (Solid), **ngx-sonner** (Angular). shadcn/ui's toast is Sonner.

Use this entry when the stack has no Sonner port (plain JS, server-rendered pages, other
frameworks) or to check a custom toaster against the same behavior.

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `TOAST_MS` | 4000 ms | a toast stays this long; paused while hovered, focused or the tab is hidden |
| `VISIBLE_TOASTS` | 3 | toasts beyond this fade out of the deck |
| `GAP_PX` | 14 px | lift per toast when stacked, gap when expanded |
| `SCALE_STEP` | 0.05 | each toast behind the front one is 5% smaller |
| `SWIPE_THRESHOLD_PX` | 45 px | a slow swipe down this far dismisses |
| `SWIPE_VELOCITY` | 0.11 px/ms | a faster swipe dismisses at any distance |

Motion: position, scale and height move with one 400 ms `ease` transition; leaving takes
200 ms ease-in (the front toast slides down, the others fade).

## Behavior

1. `createToaster({ expand })` mounts an `<ol>` fixed at the bottom right (height 0; toasts are
   absolutely positioned from its bottom). `show(opts)` returns an id; `update(id, opts)`
   changes type/text in place (and restarts its timer); `dismiss(id)` is idempotent and fires
   `onRemove` once.
2. **Layout** (one function, run on every change): with `i` = toasts in front of this one,
   stacked → `translateY(-GAP_PX × i) scale(1 − SCALE_STEP × i)` and the **front toast's
   height**, so toasts of different heights still peek out evenly; expanded →
   `translateY(−(sum of the heights in front + GAP_PX × i))`, `scale(1)`, real height.
   `transform-origin: top` so the peeking sliver is exactly `GAP_PX`.
3. **Entry:** append at `translateY(100%)`, opacity 0, force a reflow, then lay out. CSS
   **transitions**, not keyframes: a toast added mid-animation retargets smoothly instead of
   jumping.
4. **Gap filler:** each toast has an `::after` covering the gap above the next toast, so moving
   between toasts doesn't collapse the deck. The clipping of stacked toasts lives on an inner
   wrapper so it doesn't clip that filler.
5. **Timers:** each toast keeps its remaining time. One paused state (hovered OR focus inside OR
   `document.hidden`) stops all of them; resuming continues from what's left.
6. **Swipe:** pointer capture on pointerdown (the drag survives leaving the toast). Down
   follows the pointer, up is resisted (÷4). On release: distance ≥ `SWIPE_THRESHOLD_PX` or
   velocity (distance ÷ drag time) > `SWIPE_VELOCITY` dismisses; otherwise it snaps back.
7. **Promise:** loading toast first (no timer); on settle, `update` to success/error with the
   message (a string, an `{ title, description }` object, or a function of the result).

## Keyboard & touch

- Alt+T focuses the newest toast; Tab moves through its buttons; Esc dismisses the focused
  toast. When a focused toast leaves, focus goes to the next toast, or back where it came from.
- Focus inside the deck expands it and pauses the timers.
- Each toast is `role="status"` (`aria-live="polite"`); errors are `role="alert"`.
- Touch: swipe down to dismiss; the close button is always visible (no hover on touch).
- `prefers-reduced-motion`: no transform transitions, only opacity and height.

## Pitfalls

- Keyframe animations for the stack: adding toasts quickly makes older ones jump into place.
- Back toasts at their own height: a tall toast behind a short one sticks out much more.
- Collapsing when the pointer crosses the gap between expanded toasts: fill the gaps.
- `overflow: hidden` on the toast itself clips the gap filler.
- Timers that keep running while the tab is hidden: the toast is gone before anyone sees it.
- A drag that ends when the pointer leaves the toast: capture the pointer.
- Threshold-only swipe: a quick flick feels ignored. Add the velocity check.
- Errors that vanish after 4 s while the user looks elsewhere: for errors that need action,
  pass a longer `duration` or `Infinity` and an action.

## Porting notes

- **React:** use Sonner (`toast()`, `toast.promise()`, `<Toaster />`); it implements exactly
  this. Keep the constants above if you build your own.
- **Other stacks:** keep the single `layout()` that derives every toast's transform from its
  index and the measured heights; render-driven frameworks can put those values in CSS
  variables on each toast.
- Other entries carry a copy of this toaster between the `--- toaster` markers
  (`undo-toast`, `floating-island`). Port this entry, not the copies.

## Origin

The stacking toast popularised by Sonner (Emil Kowalski, MIT). Behavior re-implemented from his
write-up "Building a toast component"; no code copied. The values (14 px lift, 0.05 scale,
4 s, velocity 0.11, three visible) are the ones the write-up and Sonner's defaults use.
