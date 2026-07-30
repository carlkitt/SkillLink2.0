# 03 — Plan & Task Breakdown

## Unit of Work

The unit of work on SkillLink is **one screen, or one clearly-named feature,
per branch** — matching the structure of `TASKBOARD.md`. This keeps each
task reviewable in isolation and keeps an agent's context window focused on
one part of the design system at a time.

Do not combine unrelated screens into one task ("Messages + Profile
polish") even if they're small — open two tasks. Do combine tightly-coupled
work that can't ship independently (e.g. a new post-schema field and its
corresponding form input are still two tasks, but the frontend task's Start
Condition depends on the backend task merging first).

## How a Task Is Broken Down

Every task in `TASKBOARD.md` follows this fixed shape:

1. **Owner** — which subagent role (`docs/02`).
2. **Branch Name** — `feature/<short-name>`.
3. **Start Condition** — what must already be merged to `main` before this
   branch starts (dependency ordering).
4. **Read First** — the exact doc/section list this task needs (kept
   minimal — see `docs/05-context-management.md`).
5. **Scope** — a bulleted, literal list of what to build. If it's not
   listed, it's not in scope.
6. **Out of Scope** — explicitly named adjacent work the task must NOT do,
   even if it would be convenient to bundle in.
7. **Expected Files to Modify** — a concrete file list, so the diff can be
   sanity-checked against expectation before merge.
8. **Acceptance Criteria** — testable, specific conditions (see
   `docs/04-exit-criteria-gates.md`).
9. **Before Coding Prompt** — the literal prompt to run before writing any
   code (see `docs/07-trajectory-review.md`).

## Breaking Down a New Screen

When a screen doesn't exist yet, split it into layout-first and
interaction-second tasks wherever the screen has meaningfully separable
static vs. dynamic parts — mirroring how Create Post is naturally two
concerns (composer form vs. live preview panel) or how Messages is two
concerns (conversation list vs. active thread + hire/application cards).
Prefer more, smaller tasks over one large one whenever a screen has more
than ~3 distinct zones (see each screen's layout breakdown in
`TASKBOARD.md`).

## Sequencing Rule

Backend endpoints a screen depends on are always a Start Condition, never a
parallel task, unless the frontend task is explicitly scoped to build
against mocked/static data first. Check `TASKBOARD.md`'s Suggested Work Plan
before opening a branch that assumes an endpoint that doesn't exist yet.

## When a Task Turns Out Bigger Than Planned

If, during the Before Coding Prompt summary, the agent discovers the task
is actually two tasks (e.g. "Post Detail Screen" turns out to need both the
comments panel and a new nested-reply backend endpoint), it says so in the
summary and proposes the split rather than silently expanding scope.
