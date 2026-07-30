# 12 — Feedback & Iteration Loop

## Where Feedback Comes From

On a solo portfolio project, feedback has three sources, each feeding back
into the framework differently:

1. **Carl's own review** (trajectory + exit-criteria review, `docs/07`,
   `docs/04`) — feeds back into the *current* task, immediately.
2. **Public reaction** (the project is shared on LinkedIn as a
   work-in-progress) — feeds back into *prioritization*, i.e. what goes on
   `TASKBOARD.md` next, not into any single merged task.
3. **Bugs found post-merge** — feed back into `CLAUDE.md`'s gotchas list
   (§5) so the same mistake isn't repeated by a future task.

## The Loop

```
Task merged → observed in use (manual testing / public feedback) →
  issue identified → classified (bug / design drift / new gotcha / scope gap) →
  routed to the right doc or a new TASKBOARD.md task → next task benefits
```

## Classifying Feedback

| Type | Where it goes |
|---|---|
| A screen doesn't match the Hire screen's language | New/updated task in `TASKBOARD.md`, tagged as a design-consistency fix, reviewed against `docs/08` Design Guardrails |
| A recurring engineering bug (e.g. a populate() chain slipped back in) | Added to `CLAUDE.md` §5 as a named gotcha, and to the relevant skill in `docs/02` so future tasks check for it proactively |
| A task's acceptance criteria turned out incomplete | `docs/04-exit-criteria-gates.md` pattern updated so the same gap is caught earlier next time |
| A genuinely new feature request from public feedback | New task added to `TASKBOARD.md` following the standard task shape (`docs/03`) |
| A spec was ambiguous and got resolved ad hoc during implementation | The resolution gets written back into the relevant screen's spec source so it's not ambiguous next time |

## Closing the Loop, Not Just Logging It

Feedback that only gets logged and never routed into a doc or a task is
feedback that will be re-learned the hard way later. Every item above ends
in a concrete edit — a `CLAUDE.md` gotcha entry, a `TASKBOARD.md` task, or a
doc update — not just a note.

## Iteration Cadence

Given the project's current polish-and-completion phase, prioritize
iteration on:
1. Design-consistency gaps against the Hire screen (highest visibility in
   any public demo/screenshot).
2. Known-gotcha regressions (calling, populate, gesture conflicts) — these
   are silent failures that are easy to miss in a quick demo but break
   real usage.
3. New feature scope, sequenced per `TASKBOARD.md`'s Suggested Work Plan.

## Review Cadence for This Framework Itself

The framework docs (`CLAUDE.md`, `docs/01`–`12`) are not static. If a
pattern in this doc set stops matching how work actually gets done —
because the project's needs evolved past its early scope — update the doc,
don't just work around it silently. A framework that's quietly ignored is
worse than no framework.
