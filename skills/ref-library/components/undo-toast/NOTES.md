# undo-toast

Three feedback patterns that work as one loop: **undo toast**, **inline confirm** and
**change highlight**.

## What

- **Undo toast:** every action ends in a toast that says what happened. Reversible actions
  carry an Undo button, and Ctrl/Cmd+Z does the same.
- **Inline confirm:** a destructive button turns into its own confirmation ("Confirm", red) on
  the first click. A second click runs the action; doing nothing for a moment disarms it. No
  modal.
- **Change highlight:** whatever an action changed (and whatever an undo restored) flashes
  briefly, so you see what moved.

## Why

Modal "Are you sure?" dialogs get clicked through by habit and still don't let you take an
action back. Undo is the real safety net. Inline confirm keeps the one extra step that destructive
actions deserve, right where the pointer already is. The highlight answers "what did that just
do?" without reading.

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- **Sonner** (React; ports: `vue-sonner`, `svelte-sonner`, `solid-sonner`, `ngx-sonner`):
  `toast('Deleted', { action: { label: 'Undo', onClick } })` gives the toast and the Undo
  button. The undo stack, Ctrl/Cmd+Z, relative reverts and focus handling from this entry are
  still yours to add.
- Inline confirm and change highlight: None known as dedicated libraries; they're a few lines
  (see PATTERN CORE).

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `TOAST_MS` | 5000 ms | toast stays this long (paused while hovered or focused) |
| `CONFIRM_MS` | 3000 ms | inline confirm reverts to its normal state after this long |
| `HIGHLIGHT_MS` | 1200 ms | changed rows flash this long, then fade |
| `MAX_TOASTS` | 3 | older toasts are dropped beyond this |

The toasts come from `toast-stack` (a copy of its toaster sits between the `--- toaster`
markers): they stack into a deck, fan out on hover, swipe down to dismiss, and use its motion
and stacking constants. This entry adds the undo stack, inline confirm and highlight on top.

## Behavior

1. `perform({ label, apply, revert, changed })` runs `apply`, flashes `changed()`, shows a toast
   with `label` + Undo, and pushes the entry on the undo stack.
2. Undo (button or Ctrl/Cmd+Z) reverts the newest entry still on screen, flashes what it
   restored, and hides its toast. The view must call `onGone` whenever a toast leaves (expired,
   trimmed, undone): from then on its action can't be undone. If focus was on the toast, it moves
   to the restored item.
3. Timers pause while the deck is hovered **or** has focus, or the tab is hidden (one paused
   state, handled by the toaster), and resume only when none holds.
4. Inline confirm: first activation arms the button (label and color change). Second activation
   within `CONFIRM_MS` confirms. Timeout, blur or Esc disarm it. The confirmed delete then goes
   through `perform`, so it gets a toast with Undo too.
5. Highlight: add `.changed` (instant background), remove it after `HIGHLIGHT_MS`; the CSS
   transition fades it back.

## Keyboard & touch

- Ctrl/Cmd+Z undoes the latest action unless focus is in a text field, select or
  contenteditable (there it's the field's own undo).
- Deleting by keyboard moves focus to the neighbouring row.
- Each toast is `role="status"`, `aria-live="polite"`: screen readers hear the label.
- Tab (or Alt+T) reaches the Undo button; focusing it pauses the timers.
- Inline confirm works with Enter/Space twice; Esc disarms.

## Pitfalls

- Undo that refetches or rebuilds the list instead of reverting the exact change: the row
  jumps, or another user's edit is lost. Keep a precise `revert`.
- Restoring a deleted row at the end of the list: remember its **index**, not its next sibling
  (the sibling may have been deleted too).
- Absolute reverts ("set done back to false") break when toasts are undone out of order: make
  reverts relative (flip back) or the entries independent.
- Removing the row that holds keyboard focus drops focus to `<body>`: move it to the next row
  first (`moveFocusBeforeRemoval`).
- A toast that hides while the user is reaching for Undo: pause on hover and focus.
- Inline confirm that stays armed forever: one stray click later deletes. Always disarm.
- Ctrl+Z hijacked inside inputs.
- Highlighting with an animation that loops or a color that reads as an error.

## Porting notes

- **React:** a `useUndo()` context holding the stack and exposing `perform`. Toasts in a portal.
  Libraries like Sonner handle the toast UI; keep this file's undo stack and timings.
- Server actions: apply optimistically, call the server, and let `revert` also cancel or
  compensate if the call fails (show an error toast in that case).
- Bulk actions (see `floating-island`) pass all changed rows to `changed()`.

## Origin

Own pattern: the user's house rules (ui-taste `feedback.md`), seen in their validation
prototypes, re-implemented here.
