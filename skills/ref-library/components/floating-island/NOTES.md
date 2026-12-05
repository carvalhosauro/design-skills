# floating-island

Bulk actions in a pill floating at the bottom center of the screen, shown only while
something is selected.

## What

Select one or more rows and a dark pill floats in from the bottom: "N selected" plus the bulk
actions and a clear button. Clear the selection (✕, Esc, or after an action) and it floats away.
The page layout never moves to make room.

## Why

Toolbars that appear above a table push the content down and make rows jump under the
pointer. A floating island sits over the content and is always in the same place, near where
the thumb and eye end up after selecting. It also scales: the same island works for a table, a
grid of cards or a calendar.

## Libraries

Use one of these when the project's stack fits; port this entry only when none does.

- None known for the island itself: it's a fixed element plus the selection count (a few lines).
- Selection: **TanStack Table** row selection (`getIsSomeRowsSelected`, `toggleAllRowsSelected`;
  add Shift-range yourself or with a row-click handler).
- Result toasts: **Sonner** `toast.promise()` (see `toast-stack`).
- Enter/leave motion: CSS transitions are enough; Motion (`AnimatePresence`) if the project
  already uses it.

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `ISLAND_IN_MS` | 240 ms | island floats in (ease-out) |
| `ISLAND_OUT_MS` | 160 ms | island leaves faster (ease-in) |

## Behavior

1. `createSelection(ids, onChange)` owns the selection. `toggle(id)` flips one row and sets
   the anchor; `toggle(id, { shift: true })` sets the range from the anchor to `id` to the
   anchor's state.
2. The header checkbox selects all / none and shows the indeterminate state for partial
   selections.
3. `syncIsland(island, count)` shows the island when `count > 0`, updates the count (tabular
   numbers), and makes it `inert` while hidden so Tab skips it. While leaving it keeps the last
   label, so the text doesn't flash "0 selected" on the way out.
4. An action applies to the selection, the table re-renders, then the selection clears and the
   island leaves; if focus was in the island it moves to the table.
5. Esc clears the selection, unless another overlay already handled it (`defaultPrevented`): a
   menu or dialog open over the table closes first, the selection stays.
6. **Status toast:** the action is applied optimistically and its request runs behind a
   `toast-stack` promise toast: "Marking 2 orders done…" → "2 orders marked done", or an
   error toast (`role="alert"`) that says the change was rolled back. Each action returns a
   **relative** revert (un-mark the rows it marked, remove the copies it made, put deleted rows
   back at their indexes), so a failure or an Undo only rolls back its own change.
   Delete's success toast carries Undo.

## Keyboard & touch

- Checkboxes are real inputs: Space toggles; Shift+click for ranges.
- Esc clears. When the island is visible it's in the Tab order after the table; hidden, it's
  inert.
- The count is announced from a live region outside the island.
- Touch: the island sits above the bottom safe area (`env(safe-area-inset-bottom)`) and fits
  narrow screens (max-width, tighter buttons). Give checkboxes a larger hit area in production
  (the demo's are 16 px).

## Pitfalls

- Pushing the table down with an inline toolbar: rows move under the pointer.
- Island covering the last rows: add bottom padding to the page equal to the island's height.
- Count changing width as it grows (1 → 10 → 100): tabular numbers and a min-width.
- Selection surviving a delete/filter with ids that no longer exist (`setIds` prunes them).
- Keeping the island focusable while hidden.
- A bulk action with no result feedback: the island leaves and nothing says whether it worked.
- Reverting a failed request with a snapshot of the whole table: it also wipes changes made
  while the request ran. Revert only what this action changed.
- Toasts and island both at the bottom on phones: lift the toaster above the island.

## Porting notes

- **React:** selection state in the table's parent; island in a portal; `inert` attribute
  (React 19) or `aria-hidden` + `tabIndex=-1` on its buttons.
- **TanStack Table:** use its row selection state; the island only reads the count and the
  selected rows.
- Respect `env(safe-area-inset-bottom)` on mobile.

## Origin

Own pattern: the user's house rules (ui-taste `motion.md`, `overlays.md`), seen in their
validation prototypes, re-implemented here.
