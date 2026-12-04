# Completeness

Most of my questions on a new screen are "how do I…?" and "what happens when…?". Answer them in the
design before I ask.

## Entity inventory (do this before drawing)

For each entity on the screen (contact, product, ingredient, recipe, channel, tag…), write down:

| Check | Question |
|---|---|
| Create | Where? One button per screen; quick-create from pickers? |
| Read | List and detail; does a row open a full detail page? |
| Edit | Inline for frequent fields, full edit on detail. Visible at rest? |
| Delete | Where, confirm inline, Undo? |
| Activate / deactivate | Is there an on/off state? Indicator in list and detail? |
| Bulk | Multi-select actions? Each with its "which one?" step? |
| States | Empty, loading, error, finished/archived, inactive |
| Volume | 0, 1, many, very many (long lists, long names, big numbers) |
| Media | Images: upload, crop/zoom preview that matches the result, more than one? |
| Variants | Other ways the same thing can be set (e.g. a cost from a recipe sheet *or* typed directly)? |
| Navigation | Switch to a sibling without going back? Breadcrumb? |
| Shortcuts | Save, close, confirm, next/previous? |

Every row either has an answer in the design or becomes a question to the user.

## Everything shown works

In a prototype, every visible button, link, tab and menu item does something. Icons render.
Previews match their output (a crop preview that showed a different area than the zoom was
flagged). If a part is intentionally not interactive yet, label it ("not wired yet").

- Why: "it's not working" and "it's broken" made up about a seventh of all my comments.

## Sections are filled

Don't leave placeholder tabs or sections. If a section is in the nav, it has content; if it's
out of scope, leave it out and say so.

## Ask, don't guess, on domain meaning

When a field's meaning depends on state, ask the user instead of inventing a rule. Examples of
the questions to raise:

- "'Assignee' — is that whoever is handling it now? What does it show when every conversation is
  finished?"
- "Does a suggestion stay after it's applied, or after the problem is solved another way?"
- "Does this channel actually support message consent?"
- "Are there other ways to set this value besides <the one shown>?"
- "Should this be named (searchable by name) or anonymous?"

Put these questions in your hand-over message, grouped, with the assumption you used in the
meantime.
