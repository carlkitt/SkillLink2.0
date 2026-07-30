---
name: agent
description: Describe what this custom agent does and when to use it.
argument-hint: The inputs this agent expects, e.g., "a task to implement" or "a question to answer".
# tools: ['vscode', 'execute', 'read', 'agent', 'edit', 'search', 'web', 'todo'] # specify the tools this agent can use. If not set, all enabled tools are allowed.
---

<!-- Tip: Use /create-agent in chat to generate content with agent assistance -->

# AGENTS.md — SkillLink

> This file exists because some agent tools (Cursor, Copilot Workspace, etc.)
> look for `AGENTS.md` specifically instead of `CLAUDE.md`. **The two files
> must always say the same thing.** `CLAUDE.md` is canonical — if you need to
> change project instructions, edit `CLAUDE.md` first, then mirror the change
> here. Do not let them diverge.

## Read This First

1. `CLAUDE.md` — full project instructions (architecture, design system,
   gotchas, conventions). Everything below is a summary pointer into it.
2. `README.md` — human-facing overview and local setup.
3. `TASKBOARD.md` — the actual task list, one entry per screen/feature.
4. `docs/01` through `docs/12` — the agentic-development framework this
   project runs on (spec-first, subagent roles, task breakdown, exit
   criteria, context management, sandboxing, trajectory review, guardrails,
   verification loops, retrieval stack, CI, feedback loop).

## Quick Facts an Agent Needs Immediately

- **Stack:** Flutter/Dart frontend (iOS + Android) · Node.js/Express +
  MongoDB/Mongoose backend (Render) · Socket.io WebRTC signaling (Koyeb) ·
  Cloudinary image hosting · `flutter_map` + CartoDB Dark tiles for maps.
- **Design:** dark theme, purple accent, Tabler Icons, Hire screen is the
  visual reference standard for every new screen.
- **State:** Provider (`AuthProvider`, `ConversationProvider`) +
  singletons (`WebSocketService`, `GlobalMessageListener`,
  `BackgroundService`).
- **Owner:** solo project, Carl owns both frontend and backend. No team lead
  to catch mistakes — the plan-approval step in every task is the safety net.

## Agent Roles (see `docs/02-subagents-skills-hooks.md` for detail)

| Role | Owns |
|---|---|
| Frontend Agent | `lib/` — Flutter screens, widgets, providers, services |
| Backend Agent | `backend/` — Express routes, Mongoose models, sockets |
| Signaling Agent | Koyeb Socket.io signaling server only |
| Review Agent | Trajectory review + exit-criteria gate before merge |

## Non-Negotiables

- Never code before a task's "Before Coding Prompt" plan is approved.
- Never chain Mongoose `.populate()` calls — use a single nested object.
- Never persist Cloudinary's full response object — `secure_url` string only.
- Never touch more than one of the three architecture layers (Main Backend /
  Signaling Server / Peer Media) in a single task unless the task says to.
- Never deviate from the dark theme / Hire-screen visual language.

Full detail lives in `CLAUDE.md`. This file is a fast-orientation summary, not
a replacement for it.
