# 05 — Context Management

## Principle

Load only what a task needs. SkillLink's own docs are structured precisely
so an agent never has to hold the entire project in context to do one
screen's worth of work — see `docs/10-retrieval-stack.md` for the exact
per-task-type reading list.

## Always-Loaded Context (small, load every task)

- `CLAUDE.md` §1–6 (project summary, architecture table, design tokens,
  data-layer rules, gotchas) — this is small enough to be cheap insurance
  against reintroducing a known bug.
- The single relevant `TASKBOARD.md` task block — not the whole file.

## Conditionally-Loaded Context

| If the task touches... | Also load |
|---|---|
| Any UI screen | The Hire screen's layout description (design reference) + the target screen's layout section in the SkillLink docs |
| Post types / feed rendering | The post-type behavior notes (Skill Showcase / Wanted / Announcement / Availability / Shop) |
| Messaging or calling | `CLAUDE.md` §5 gotchas (CallScreen teardown, nested PageView) in full, not summarized |
| Any Mongoose query with a populated field | `CLAUDE.md` §4 data-layer rules, verbatim |
| Location/map features | The map panel spec (radius circle, clustering, `@2x` tile gotcha) |
| CI or tooling | `docs/11-agentic-cicd.md` only |

## What to Explicitly Leave Out

- Other screens' full layout specs when they're not the target of the task.
- Backend implementation detail when the task is frontend-only, and vice
  versa — the API contract (endpoint + shape) is enough; the agent does not
  need the route handler's internals.
- Historical/completed `TASKBOARD.md` entries once merged, beyond their
  one-line status.

## Context Refresh Points

Re-pull the relevant doc section (don't rely on memory of it from earlier
in a long session) at:

- The start of a new task, even within the same session.
- Immediately before writing to any file governed by a known gotcha
  (`CallScreen`, any `populate()` call, Cloudinary upload handling).
- After any human correction mid-task — treat it as a signal the loaded
  context was incomplete, and check whether a doc section should be pulled
  in before continuing.

## Long-Session Discipline

On a solo project, sessions run long. If a session has touched more than
one screen/feature, verify before writing further code that the currently
loaded design tokens and gotchas are still the SkillLink ones and haven't
been silently displaced by whatever was loaded for the previous task.
