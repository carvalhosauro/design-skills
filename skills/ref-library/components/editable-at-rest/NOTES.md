# editable-at-rest

Values you can edit in place look editable before you hover them.

## What

Each editable value sits in a soft container with a pencil icon, visible at rest. Hover makes
the container stronger. Click, Enter or F2 turns it into an input with the text selected;
Enter, Tab or clicking away saves; Esc cancels. The saved value flashes once. Invalid input
keeps the editor open with a red ring.

## Why

Hover-only affordances don't exist on touch and are invisible until you happen to point at the
right spot. If something is editable, it should say so at rest, quietly enough not to clutter
the screen.

## Constants

| Constant | Value | Meaning |
|---|---|---|
| `SAVE_FLASH_MS` | 1200 ms | saved value flashes this long |

## Behavior

1. `makeEditable(el, { parse, format, onSave })`. At rest, `el` shows `format(value)` and the
   pencil, and is focusable with `role="button"`.
2. Activate (click / Enter / F2): replace the content with an input, `input.select()`.
3. Commit (Enter / blur): `parse(text)` → `{ ok, value }`. Not ok → red ring, stay in the editor.
   Ok and changed → save, `onSave(value)`, flash. Unchanged → just close.
4. Cancel (Esc): restore the previous display, no save.
5. After closing, focus returns to the value so keyboard users keep their place.

## Keyboard & touch

- Tab reaches each value; Enter or F2 edits; Enter saves; Esc cancels.
- The accessible name reads "Price: 4.20, edit".
- Touch: the container is the tap target (at least 34 px tall).

## Pitfalls

- The input's Enter bubbling to the wrapper's keydown handler reopens the editor right after
  saving. Stop propagation in the input.
- Pencil only on hover: back to invisible affordances.
- Layout shift between display and input: same height, padding and font in both states.
- Parsing locale numbers: accept both `12.5` and `12,50` for money; format consistently.
- Saving on blur when the value is invalid: keep the editor open instead of silently reverting.

## Porting notes

- **React:** an `<EditableValue value parse format onSave />` component with an `editing` state;
  focus the input in an effect and select its text.
- Forms with many fields: still save per field (optimistic + undo toast), not a global Save.
- Use the design system's input styles for the editing state.

## Origin

Own pattern: the user's house rules (ui-taste `affordance.md`), seen in their validation
prototypes, re-implemented here.
