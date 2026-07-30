# 10 — Retrieval Stack

## Purpose

A fixed, minimal reading order per task type, so an agent retrieves exactly
what it needs and nothing more — this is the practical enforcement mechanism
for `docs/05-context-management.md`.

## Always, Every Task

1. `CLAUDE.md` (full — it's short by design)
2. The specific `TASKBOARD.md` task block

## Then, By Task Type

**New or modified UI screen:**
3. That screen's layout section (as described in `TASKBOARD.md`'s Scope and
   in the project documentation's screen-by-screen breakdown)
4. The Hire screen's layout description, as the design baseline
5. `docs/01-specification-first.md`
6. `docs/08-guardrails.md` (Design Guardrails section)

**Post/feed-related feature (any post type):**
3. The post-type behavior matrix (Skill Showcase / Wanted / Announcement /
   Availability / Shop — which get location, which get Hire vs. Apply)
4. `docs/01-specification-first.md`
5. `docs/03-plan-task-breakdown.md`

**Backend endpoint work touching Mongoose models:**
3. `CLAUDE.md` §4 (Data Layer Rules) — read in full, not summarized
4. `docs/06-sandboxing-isolation.md`
5. `docs/09-verification-loops.md` (backend checks section)

**Messaging or calling feature:**
3. `CLAUDE.md` §5 (gotchas — CallScreen teardown, nested PageView) in full
4. `docs/06-sandboxing-isolation.md` (layer isolation — WebRTC never
   through the servers)
5. `docs/09-verification-loops.md` (boundary-condition section — call state
   transitions, message status chain)

**Map / location feature:**
3. The map panel spec (radius circle, clustering, locate-me, `@2x` tile
   gotcha)
4. `docs/09-verification-loops.md` (radius boundary verification)

**CI / tooling task:**
3. `docs/11-agentic-cicd.md`
4. `docs/09-verification-loops.md`

**Anything touching the plan-before-code process itself:**
3. `docs/07-trajectory-review.md`
4. `docs/04-exit-criteria-gates.md`

## Retrieval Anti-Patterns

- Pulling every doc "just in case" — this dilutes attention and is exactly
  what the numbered, task-typed list above exists to prevent.
- Skipping the always-loaded `CLAUDE.md` because "I already know the design
  system" — re-pull it every task; memory drift across a long session is a
  real failure mode, not a hypothetical one.
- Reading a doc's title/summary and assuming its content instead of opening
  it — several of these docs (§4, §5 gotchas especially) contain specific,
  non-obvious detail that a title alone won't convey.
