# 01 — Specification First

## Principle

No code is written against an assumption. Every task starts from an explicit,
agreed spec — not from "I think this is what a hire request card should look
like." On SkillLink the spec for any given task is assembled from three
sources, in this order:

1. **`CLAUDE.md`** — architecture, design system, data-layer rules, gotchas.
2. **The relevant screen entry in `TASKBOARD.md`** — layout description,
   scope, out-of-scope, acceptance criteria for that specific screen/feature.
3. **The Hire screen** as the live visual reference — when a spec is silent
   on spacing, card treatment, or color usage, the Hire screen is the
   fallback source of truth, not the agent's own judgment.

If a task touches something none of the three sources cover, the agent stops
and asks — it does not invent a design or an API contract.

## What Counts as "Spec Complete" for SkillLink

A task is spec-complete when the agent can answer all of the following
without guessing:

- **Screen/feature layout** — which zones exist (e.g. Nearby screen: header →
  filter panel → posts list → map panel), and what each zone contains.
- **Post/data type awareness** — does this feature behave differently per
  post type (Skill Showcase / Wanted Post / Announcement / Availability /
  Shop)? E.g. only Shop and Wanted posts require a location; Hire vs Apply
  as the primary action differs by type.
- **API contract** — exact endpoint(s), request/response shape, and which
  backend layer owns it (Main Backend vs Signaling Server — see
  `docs/06-sandboxing-isolation.md`).
- **State ownership** — is this Provider-managed (`AuthProvider`,
  `ConversationProvider`), a singleton service, or purely local widget
  state?
- **Empty/error/loading states** — SkillLink screens are expected to define
  these explicitly (e.g. Recent Activity's "No recent activity" empty
  state, My Requests' per-status filter with zero results).

## Spec Sources Are Additive, Never Contradictory

If the Hire screen's established pattern conflicts with a literal reading of
a task description, treat that as a spec gap, not a green light to pick one.
Flag it and ask, rather than silently overriding the design-consistency rule
in `CLAUDE.md` §3.

## Anti-Pattern to Avoid

Writing a screen "close enough" to what's described and letting review catch
the drift. On a solo-owned project, review capacity is limited — the cost of
an unclear spec is paid later, at higher cost, in `docs/07-trajectory-review.md`.
Front-load the clarification instead.
