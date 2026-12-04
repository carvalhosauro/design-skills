# ui-taste skill — design

**Date:** 2026-12-04
**Status:** approved 2026-12-04 (builder check done; open questions answered by the user)
**Repo:** `design-skills` (new, local at `~/repo/me/design-skills`; GitHub remote is the user's call)
**Related:** the user's `skills` repo — `code/frontend/pick-ui-library` (portable-skill conventions) and
`docs/superpowers/specs/2026-09-24-unified-ui-ux-design.md` (never implemented; see Constraints)

## Intent

The user designs product screens with agents — in **Claude Design** (claude.ai canvases) and
**locally** (Claude Code, React). On two products they are pushing hard on (a customer-service /
messaging app and a food-service management app) they
left ~55 review comments in one night, and most are the *same corrections repeated*: motion that
doesn't come from where you clicked, no undo toast, low-contrast destructive buttons, dead
whitespace, money wrapping onto two lines, "how do I edit/delete this?", "is this in the project's
pattern?".

They want a skill that applies their taste **while the agent generates** a screen, so those
comments stop being needed. Success: on the next screens, the user writes noticeably fewer
comments of the kinds catalogued below, and the ones left are about product/domain, not craft.

## Goals

- Encode the user's recurring UI/UX rules so they are applied during generation.
- Make the agent think through completeness (CRUD, states, power-user paths) *before* drawing.
- One skill that works unchanged in Claude Design (uploaded zip) and locally (Claude Code plugin).
- A repo script that packages it as a zip for claude.ai, so the repo stays the single source.

## Non-goals

- A post-hoc review/QA skill (deferred; same rules can be reused later).
- Mechanical guardrails: contrast lint, overflow check, Playwright click-through (later, local-only).
- The "harvest" skill that reads new canvas comments and proposes rule updates (phase 2).
- Project tokens (colors, fonts, radii) — those live in each project's design system.
- Replacing or editing `impeccable`.

## Anti-goals

- Generic "good design" advice that duplicates `impeccable`. Every rule must trace to something
  the user actually asked for.
- A long SKILL.md that bloats context on every screen. Core stays short; detail lives in references.
- Rules stated as taste without a checkable form ("make it feel nice"). Each rule says what to do
  concretely (e.g. "close duration < open duration").
- Overriding a project's design system. The skill defers to the DS for tokens and existing
  components; it adds behavior and judgment on top.

## Constraints

- **Portable:** markdown only. No scripts, binaries, or network calls the skill depends on.
  Relative links from SKILL.md to `references/*.md` only (works both in claude.ai and locally).
- **claude.ai upload format:** zip whose root folder is the skill dir with `SKILL.md`
  (frontmatter `name`, `description`). Builder verifies current limits (description length, size)
  against Anthropic's docs before finalizing.
- **Repo conventions** (new repo, layout modeled on `emilkowalski/skills`): skills live at
  `skills/<name>/SKILL.md` with topic files beside it; `.claude-plugin/{marketplace.json,plugin.json}`
  makes the repo installable as the Claude Code plugin `design-skills` (skills invoked as
  `/design-skills:<name>`); README carries the catalog; scripts get a `tests/*.test.sh`.
- **Coexistence with impeccable:** the Sept-2026 spec wanted a single UI/UX skill to avoid
  trigger competition. It was never built; `impeccable` is installed standalone. This skill is a
  second, narrow one. Its description must say it is the user's house rules, used *together with*
  impeccable/any design skill whenever creating or changing a screen — complementing, not
  competing.
- Skill text in English (repo convention); the agent still answers in the user's language.

## Approaches

| | Shape | Trade-off |
|---|---|---|
| **A (picked)** | One skill: short SKILL.md (process + core rules) + `references/` by theme | One trigger, all rules active; one zip. Cost: core must stay lean. |
| B | Several small skills (motion, feedback, completeness…) | Generating a screen needs all of them; separate triggers fire unreliably; N uploads to keep in sync. |
| C | Rules inside each project's DS artifact | Claude Design reads it natively, but doesn't travel: one product wouldn't inherit the other's lessons; duplicated per project. |

User picked **A** on 2026-12-04.

## Decided by the user

- Apply at generation time (not post-hoc review) — first.
- Runs in both Claude Design and locally.
- Approach A.
- Source material: the user's comments on the redesign canvases of both products (personal
  account). Comments from the user's other account are not reachable from here; they may be added
  later by the user pasting/exporting them.

## Design

### Location and name (my call)

`skills/ui-taste/` in the `design-skills` repo. Name `ui-taste`: short, says "my taste", doesn't
collide with impeccable's commands; invoked as `/design-skills:ui-taste`.

```
skills/ui-taste/
├── SKILL.md
└── references/
    ├── motion.md
    ├── feedback.md
    ├── overlays.md
    ├── density.md
    ├── affordance.md
    ├── consistency.md
    └── completeness.md
```

### SKILL.md

- **Frontmatter description** triggers on: designing, creating, redesigning, or changing a
  screen, page, component, flow, modal, table, form, or prototype — in a canvas or in code. States
  it is the user's house rules and is used alongside impeccable/other design skills.
- **Procedure** (before drawing → while drawing → before handing over):
  1. *Before:* find and read the project's design system (DS artifact, tokens file, `components/ui`);
     list each entity on the screen and its actions/states using `references/completeness.md`.
  2. *While:* apply the core rules; open the matching reference when touching that area
     (any animation → motion.md, any popover/dropdown → overlays.md, etc.).
  3. *Before handing over:* run the short self-check (core rules as a checklist) and fix misses.
- **Core rules** (~15 one-liners, each pointing to its reference). Draft, from the comments:
  1. Overlays (modal, confirm) open *from* the element that triggered them and return to it.
  2. Close is faster than open; open is never abrupt.
  3. Every expand/collapse, mode switch, and size change animates (no width jumps).
  4. Every action gives feedback: toast, with **Undo** when reversible.
  5. After an action changes data on screen, highlight what changed.
  6. Destructive: secondary placement, double confirmation, then toast with Undo; must pass contrast.
  7. Popovers float over content (never push layout) and flip up when there's no room below.
  8. Pickers offer inline quick-create when the item may not exist yet.
  9. Editable things look editable at rest (icon + container) and react on hover.
  10. No dead space: containers sized to content; no unexplained gaps; no redundant blocks
      showing the same data twice.
  11. Secondary explanations live in hover/expand, not as permanent captions.
  12. Concentric corners: inner radius = outer radius − padding.
  13. Numbers/money: tabular figures, never wrap; components sized for real values.
  14. Use the project's components and type scale; never invent a one-off dropdown/font/weight.
  15. Every entity has reachable create/edit/delete/activate, a visible state indicator, and
      sensible empty/finished states.
  16. Power paths: keyboard shortcuts for primary actions (e.g. Ctrl/Cmd+S), right-click context
      menu on rows, quick actions in lists, switch item without going back.
  17. Everything shown must work in the prototype (buttons wired, icons present) — or be marked
      as not yet interactive.

### References — content (from the comment catalogue)

- **motion.md:** spatial origin (modal from button; row → detail slides right, with `>` on hover);
  asymmetric timing; default durations and easings (*my call:* open 200–280 ms ease-out,
  close 120–180 ms ease-in; enter = fade + ease, no gimmicky multi-stage shapes); animate width on
  content change; floating bottom "island" for bulk actions; honor `prefers-reduced-motion`.
- **feedback.md:** toast anatomy (message + Undo + auto-dismiss); highlight-changed pattern;
  destructive flow; suggestions disappear once applied/resolved.
- **overlays.md:** float vs push; flip logic; upward menus from bottom bars; dropdown with search
  and quick-create; create flows as modal-from-button; keep overlays in the DS's style.
- **density.md:** sizing to content; grid splits to gain breathing room without changing
  proportions; hover-reveal for legends/tags; remove sections that only link elsewhere; independent
  scroll regions for long timelines (+ infinite scroll); one create button per screen.
- **affordance.md:** editable-at-rest pattern; active/inactive indicator; discoverable add
  actions that scale to long lists; status by color + hover label instead of text legends.
- **consistency.md:** check DS first; concentric corners; type/weight consistency; tabular numbers;
  icon centering; channel/brand icons complete.
- **completeness.md:** per-entity checklist (create, edit, delete, activate/deactivate, bulk,
  empty, loading, error, finished/archived, multiple items/images, long lists); domain-question
  prompts ("what does X mean when all Y are finished?") to surface to the user instead of guessing.

Each reference: short rules, a "why" line, and a do/don't example from the user's screens
(described in words; no images needed).

### Packaging script

`scripts/package-skill.sh <skill-dir> [out-dir]` → writes `<out-dir>/<name>.zip` (default
`dist/`, gitignored) with the skill dir as the zip root, excluding `tests/`, `UPSTREAM.md`
and dotfiles. Fails with a clear message if `SKILL.md` or its `name:` is missing, or if `name`
differs from the dir name. Test: `tests/package-skill.test.sh` (fixture skill → zip has
expected entries; missing SKILL.md → non-zero exit).

### Repo bootstrap

The repo is new; this spec also covers its skeleton:

- `README.md`: what the repo is (the user's design skills + a reference library of components),
  catalog table, install (Claude Code plugin from a local path or GitHub; `npx skills add` for other
  agents if it works with the layout — builder verifies), roadmap.
- `.claude-plugin/marketplace.json` + `plugin.json` (plugin name `design-skills`), modeled on
  emilkowalski/skills.
- `LICENSE` — MIT (*my call*, same as emilkowalski/skills; public repo).
- `.gitignore` with `dist/`.
- `components/` is **not** created here; it is the next project (see Roadmap).

README "Install" also gets a "claude.ai" subsection (run the script, upload the zip in
Customize → Skills; labels vary by plan). Mention Claude Design only if the user's test confirms
canvases load it.

### Validation

Scenario check (pattern used by reuse-refactor): ask a fresh agent, with the skill loaded, to
design two screens like the source canvases (e.g. a contact list with bulk actions + a product
cost-sheet editor) and grade
the output against the 17 core rules; then do the same without the skill to confirm the skill is
what changes the result. Fix rules that didn't land.

## Decided by the user after the builder check

- **Privacy:** public repo → anonymize. No product names, client names, or
  identifiable screens in committed files. Products become "a customer-service / messaging app"
  and "a food-service management app"; screens are described generically ("contact detail",
  "product cost sheet", "ingredients list"). Rules stay concrete. Applies to references, the
  catalogue, README, and scenario prompts.
- **Claude Design fallback:** whether Claude Design canvases load uploaded skills is unverified.
  The user tests the zip there once. If it doesn't load, the skill is **local-only for now**: keep
  the packaging script (still serves claude.ai chats), but drop any README claim about Claude
  Design. No copy of the rules into DS artifacts.

## Calls made after the builder check (mine — user to confirm while reading)

- **Source material for references:** the full comment catalogue (11 categories, ~55 comments,
  with counts) was extracted on 2026-12-04 and is the builder's input. It is committed next to
  this spec as `2026-12-04-ui-taste-comment-catalogue.md`, anonymized (see Privacy).
  The builder may re-read the canvases via the claude-artifacts MCP (`read_all_comments`) for
  exact wording; vague rules get their concrete form from the comment text, e.g. "double
  confirmation" = an inline confirm step (x → confirm) followed by an Undo toast, per the
  channel-revoke comment (catalogue §2).
- **Trigger scope:** fires when a screen, page, flow, or significant component is being designed
  or redesigned — canvas or code. Not on bug fixes or small tweaks. SKILL.md has a light path:
  small change → skip the "Before" inventory, still apply core rules + self-check. Global
  install (user-level plugin), since the user designs across several repos and claude.ai.
- **Validation:** local HTML/React prototypes graded from code + Playwright screenshots/
  interactions (motion origin, flip-up, hover, wired buttons need a rendered page); final
  acceptance is the user's next real Claude Design session.

## Roadmap (agreed order, separate specs)

1. **This spec:** repo bootstrap + `ui-taste`.
2. **Reference library** `components/<name>/` — each item: working code (React + Tailwind + Motion,
   *my call*, user may correct), a local demo gallery, and `NOTES.md` (why, timing/easing, pitfalls,
   origin/credit) + an index so "use component X as reference for Y" resolves. Seeds come from the
   user's own patterns in the catalogue (undo toast, flip popover, modal-from-origin, bulk island,
   inline-editable price, item switcher). `ui-taste` rules then point to these components.
3. **`collect-ref` skill** — capture third-party patterns from a link/screenshot/video: observe the
   live page (timings, easing, measurements), re-implement from scratch (no copied source or brand
   assets), credit the inspiration, add to the library for the user's approval.

## Left to the builder

- Exact wording of rules and references; ordering of core rules.
- Whether core rules group into headings in SKILL.md.
- Zip tooling (`zip` vs `bsdtar`), as long as the test passes on Linux.
- Scenario prompts and grading format.
