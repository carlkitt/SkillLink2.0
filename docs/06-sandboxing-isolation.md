# 06 — Sandboxing & Isolation

## Layer Isolation

SkillLink's three architecture layers (`CLAUDE.md` §2) are isolated on
purpose — a bug or bad deploy in one must not be able to take down another.
This has direct implications for how an agent works:

- **Never let a frontend task modify backend code**, and never let a
  backend task modify `lib/`. If a task legitimately needs both, it is two
  tasks (`docs/03`), sequenced with a Start Condition.
- **Never let a Main Backend task modify the signaling server**, or vice
  versa. They are different deploy targets (Render vs. Koyeb) with
  different failure domains — conflating them risks an unrelated bug taking
  down calling when only posts were being changed, or vice versa.
- **Peer media (WebRTC) is never routed through either server.** A task
  that appears to need the backend or signaling server to touch call audio/
  video is almost certainly a misunderstanding of the architecture — flag it
  rather than implementing a workaround.

## Branch Isolation

- One branch per task, cut from `main`, never from another in-progress
  feature branch unless the task's Start Condition explicitly says to build
  on top of an unmerged branch.
- No one pushes directly to `main`. The flow is always: pull latest `main` →
  feature branch → code → test → push → PR → review → merge.
- A branch's diff should be explainable entirely by its task's Scope. If a
  branch touches files outside its "Expected Files to Modify" list, that's
  a sandboxing leak — explain it explicitly in the PR or split it out.

## Data Isolation

- Local dev should point at a local or scratch MongoDB instance/Atlas
  project, never a shared production database, when a task involves schema
  changes or destructive testing (e.g. raid/loot-style logic, bulk delete
  paths, or migration scripts).
- Cloudinary credentials used for local development should be a
  non-production account/folder where feasible, to avoid polluting
  production media storage during iteration.

## Snapshot-Style Isolation for Stateful Interactions

Where SkillLink logic depends on a live, mutable resource being read and
later acted on (e.g. a hire request's status changing between when a user
opens it and when they act on it, or a call's state changing mid-handshake),
treat the initial read as a snapshot: recompute/re-validate current state
server-side at the point of action rather than trusting a value read earlier
in the flow. Do not let client-held state be the source of truth for
anything that authorizes a state transition.

## What Sandboxing Is Not

It's not an excuse to avoid touching `AppConfig` when a URL genuinely needs
updating, and it's not a reason to duplicate shared UI components per-layer.
Isolation applies to responsibility boundaries and blast radius, not to
refusing legitimate small shared-config edits called out explicitly in a
task's scope.
