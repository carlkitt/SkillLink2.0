# 02 — Subagents, Skills & Hooks

## Subagent Roles

SkillLink is solo-owned, but tasks are still scoped as if handed to
specialized agents — this keeps context small and prevents one task from
sprawling across layers.

| Subagent | Owns | Never Touches |
|---|---|---|
| **Frontend Agent** | `lib/` — screens, widgets, providers, local services | `backend/`, signaling server code |
| **Backend Agent** | `backend/` — Express routes, Mongoose models/schemas, REST controllers | `lib/`, signaling server code |
| **Signaling Agent** | Koyeb Socket.io signaling server (call handshake only) | Main Backend routes, any REST endpoint, `lib/` UI |
| **Review Agent** | Runs `docs/07-trajectory-review.md` + `docs/04-exit-criteria-gates.md` against a finished task before merge | Does not write feature code |

A single task is assigned to exactly one subagent role. If a task genuinely
needs two (e.g. "add a new field to the post schema *and* render it in the
Create Post form"), split it into two branch-sized tasks — a backend task
and a frontend task — per `docs/03-plan-task-breakdown.md`, even if the same
person/agent executes both sequentially.

## Skills (Reusable Capabilities)

Treat these as named, reusable playbooks any subagent can invoke rather than
re-deriving each time:

- **`design-match` skill** — given any new screen/component, diff its layout
  against the Hire screen's conventions (spacing scale, card border-radius,
  color tokens from `CLAUDE.md` §3, Tabler icon usage) before calling a
  screen done.
- **`post-type-branching` skill** — for any feature that touches posts,
  enumerate behavior across all five post types (Skill Showcase, Wanted,
  Announcement, Availability, Shop) explicitly rather than handling only the
  type used in the example.
- **`populate-safety` skill** — before writing or editing any Mongoose
  query with nested `populate()`, apply the single-nested-object pattern
  from `CLAUDE.md` §4 and verify against `listPosts`/`getPost`/`sharePost`
  as known-good references.
- **`call-lifecycle` skill** — for any change touching `CallScreen` or
  `CallService`, verify the full callback teardown/re-setup pattern from
  `CLAUDE.md` §5 is intact before and after the change.

## Hooks

Lightweight checks that run automatically at defined points, independent of
which subagent is working:

| Hook | Trigger | Action |
|---|---|---|
| `pre-plan` | Before a "Before Coding Prompt" is answered | Confirm the task's Read First docs have actually been read (see `docs/10-retrieval-stack.md`) |
| `pre-commit` | Before any commit | Run the relevant build check (`flutter analyze` + `flutter build` for frontend, `npm test` for backend) |
| `pre-pr` | Before opening a PR | Run the full `docs/09-verification-loops.md` checklist; block if any item is unchecked |
| `post-merge` | After merge to `main` | Note the merge in `TASKBOARD.md`'s status section; unblock any task whose Start Condition depended on it |

Hooks are process discipline, not literal CI scripts, unless a task in
`TASKBOARD.md` (e.g. "Basic CI") explicitly asks for automation — see
`docs/11-agentic-cicd.md`.
