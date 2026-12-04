# Feedback

Every action answers the question "did it work, and can I take it back?"

## Toast with Undo — the default for every action

After any action (save, apply, move, tag, delete, revoke), show a toast with a short message
naming what happened, an **Undo** button when the action is reversible, and auto-dismiss
(~5 s, paused while hovered).

- Why: it was stated as "the default for every action". Undo is also what makes fast,
  low-friction actions safe.
- Do: "Suggestion applied · Undo". "Tag removed from 3 contacts · Undo".
- Don't: silent success; a toast without Undo for something reversible.

## Highlight what changed

When an action changes values already on screen, briefly highlight those values (a background
flash or ring that fades over ~1 s).

- Why: "I couldn't tell if clicking actually changed anything" after applying a price suggestion.
- Do: applying "raise price to reach target margin" flashes the price field and the margin figure,
  and shows a toast with Undo.

## Destructive actions

1. Place them secondary: not the primary button, often in a "…" menu or as an `x` on a tag.
2. Confirm inline: the first click turns the control into a confirm state ("Revoke?" ✓ / ✕)
   or opens a small confirm popover grown from the control. No full-screen modal for routine
   deletes.
3. After confirming, toast with Undo.
4. Contrast: destructive text and buttons must reach 4.5:1 against their background. A red
   button with low-contrast text and a faint "Delete" link were both flagged as hard to read.

- Do: revoking a channel's consent = `x` on the channel tag → inline confirm → toast with Undo.

## Suggestions are not permanent

A suggestion card disappears (or collapses to a "resolved" note) once applied, or once the
problem is solved another way. Re-evaluate after every relevant change.

- Why: "Does a suggestion stay here forever, even after it's applied or resolved another way?"
