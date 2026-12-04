# ui-taste — comment catalogue (source material)

Extracted 2026-12-04 from ~55 review comments the user left on two redesign canvases:
**App M** (customer-service / messaging SaaS) and **App F** (food-service management SaaS).
Section 12 adds **App W** (a web browser), commented later the same day.
Anonymized for this public repo. `(Nx)` = how often the pattern came up. Quotes are translated
paraphrases of the user's words.

## 1. Motion with spatial origin (8x)
- A modal/confirm should open *from the button that was clicked* and return to it on close,
  "to keep spatial consistency" (2x).
- Opening animation was "too fast"; closing was fine → close faster than open.
- Expand/collapse must animate (an "How we calculate" disclosure; switching cost type).
- List row → detail: show a `>` arrow at the end of the row on hover; opening slides to the right
  "as if opening the details".
- Bulk-action bar: floating island at the bottom, enter/exit with fade + ease. A first attempt
  with a circle that morphs into a pill was rejected as unnecessary.
- Going from "1 selected" to "2 selected" made the bar widen abruptly → animate width.

## 2. Feedback and reversibility (4x)
- Every action shows a feedback toast with **Undo** — "the default for every action".
- After applying a suggestion: highlight where the value changed ("I couldn't tell if clicking
  changed anything") + toast with Undo.
- Revoking a channel consent: an `x` on the tag, inline double confirmation, then toast + Undo.

## 3. Contrast (3x)
- Red/destructive button text had low contrast; a "Delete" action was hard to read.

## 4. Density and noise (7x)
- "This container is far too airy / big for no reason, lots of white space."
- Unexplained large gap between two lines of a header.
- Proposed fix: 3-column grid — history in the right column; contact data + this container share
  left+middle, top and bottom rows — "more breathing room without changing proportions".
- Cards and pills showing the same counts → keep only the pills.
- Permanent legends → show only on hover (2x: status legend; a "Calculated by <product>" caption
  becomes an icon tag that expands on hover).
- A tab that only navigates to another screen shouldn't live in this tab bar.

## 5. Consistency with the system (8x)
- "Is this in the project's pattern?"; "aren't these dropdowns off-pattern?"
- Fonts, weights and sizes of a price block differed from the rest of the page.
- Concentric corners — "a detail I see as adding spatial coherence" (2x).
- An icon wasn't centered.
- Money values wrapped onto two lines; asked for monospaced/tabular figures, no wrapping.
- A stepper showing "25 g" broke → widen the component for real values.

## 6. Overlays and popovers (4x)
- Adding an item expanded the parent container; the list should float *over* it.
- If there's no room below, the list opens upward; from a bottom bar, menus open upward.
- Bulk actions need a second step (which tag? which funnel?) → each action has an up-chevron
  opening an upward list; the action runs only after choosing.
- Pickers should be a dropdown with quick-create inline (2x: recipe component, ingredient).

## 7. Affordance / discoverability (8x)
- "Can I set the price here? The UI doesn't say so."
- Inline-editable price: pencil *and* a container around the value at rest, plus a hover state
  on that container — not just a pencil on row hover.
- Activate/deactivate: "how does it work, where's the visual indicator?"
- "+ Component" was hidden and broken — and what if the list is very long?
- "How do I edit / delete a recipe?"; ingredient had no edit; a row's "…" menu was empty.
- Consent status: just a color dot (green/yellow/red) with the label on hover.

## 8. Power-user paths (5x)
- Keyboard shortcuts such as Ctrl+S to save.
- Native-feeling right-click menu on rows (copy link, open conversation, contact…).
- GitHub-style item switcher: chevron next to the item name opens a searchable list of items,
  so you can switch without going back.
- Quick actions in the list without opening the item: change price, activate/deactivate.
- The cover image set on an item should also appear in its avatar.

## 9. Does it actually work? (7x)
- "It's not working" (3x), "it's broken" (2x), "it has an error".
- A channel icon missing; one channel missing entirely.
- Image crop: the preview showed a different area than the zoom.

## 10. Navigation and structure (4x)
- Open the detail page instead of a right-side preview panel.
- Two "create" buttons on one screen is redundant.
- Missing pages/sections ("were the other sections done?").
- Long timeline: its own scroll region + infinite scroll, not page scroll.

## 11. Domain and state questions (6x)
- "Assignee" — what does it show when all conversations are finished?
- Does a suggestion stay forever, even after applied or resolved another way?
- Products may have cost sources other than a recipe sheet.
- Image upload: crop/zoom preview; allow more than one image.
- "Does message consent even exist on this channel?"
- Named CRM vs anonymous loyalty at the counter (open question).

## 12. Hover menus, keyboard and lists — App W (8 comments)
- Folders in a sidebar should open based on pointer speed and dwell time, not on any hover
  (→ *hover intent*); a list to the side was preferred over expanding inside the rail.
- In compact mode, moving from the folder to its list must not switch to other folders on the
  way: "it should be based on that triangle algorithm from Linear" (→ *safe triangle*).
- With the sidebar expanded, the folder expands vertically in place instead.
- Profile switcher: just a name with an up-chevron; opens an upward list with search focused,
  quick-create that opens the existing flow, each profile marked by its color.
- Arrow keys couldn't reach "Create profile" or "Private window" in that list.
- "Remove this horizontal scroll."
- Folders come before loose tabs, but "New tab" is always first so it never ends up at the
  bottom of N tabs.
- "How do I add and remove pages here?"
- In chat, asking to name the canvas's "animations to open fast" (warm tooltips: first tooltip
  waits, the next ones appear almost instantly) and the "mouse-tracking triangle", so they
  don't need explaining every time.
