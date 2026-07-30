# CLAUDE.md — SkillLink Agentic Development Framework

This file is the canonical instruction set for any AI coding agent (Claude Code,
Cursor, Copilot Workspace, etc.) working on **SkillLink**. Read this file in full
before touching any code. It is also mirrored at `AGENTS.md` for tools that look
for that filename instead — the two must never drift; if you edit one, edit both.

---

## 1. What SkillLink Is

SkillLink is a **community skills marketplace + social platform**, built with
Flutter/Dart (`com.skilllink.app`, targeting iOS and Android) on the frontend and
Node.js/Express + MongoDB/Mongoose on the backend. It connects skilled
workers (electricians, plumbers, tutors, freelancers, etc.) with people who need
their services, wrapped in a Facebook-style social feed (posts, likes, comments,
shares, messaging, voice/video calling) so the app feels like a community, not a
plain listings board.

It is a solo full-stack portfolio project owned end-to-end by Carl (frontend +
backend), shared publicly as a work-in-progress. It is currently in a **polish
and completion phase** ahead of a fuller portfolio presentation — favor
correctness, consistency, and visual polish over speed of shipping half-built
features.

---

## 2. Architecture — Three Isolated Layers

Never blur these three layers. Each is deployed and configured independently,
and an agent working on one should not need to touch the other two unless the
task explicitly says so.

| Layer | Tech | Hosting | Responsibility |
|---|---|---|---|
| **Main Backend** | Node.js/Express + MongoDB/Mongoose | Render | Auth, posts, profiles, uploads, messaging REST API |
| **Signaling Server** | Socket.io (WebRTC signaling only) | Koyeb | Call handshake — chosen for free persistent WebSocket support |
| **Peer Media** | WebRTC (`flutter_webrtc`), direct P2P | — | Actual call audio/video, never touches the backend |

Frontend talks to both backend URLs via a single `AppConfig` class. Never
hardcode URLs elsewhere. TURN relay (Metered.ca, noted as free-tier option) is
future work for the ~15% of calls that can't establish a direct P2P path.

**State management:** Provider (`AuthProvider`, `ConversationProvider`).
**Singletons:** `WebSocketService`, `GlobalMessageListener`, `BackgroundService`.
`GlobalMessageListener` is initialized exactly once, in
`_HomeWrapperState.initState()` — never per-screen, or in-app notifications
duplicate.

---

## 3. Design System — Non-Negotiable

- **Dark theme only**, purple accent identity, across every screen including
  responsive desktop layouts.
- **The Hire screen is the visual reference standard.** Any new screen must
  match its spacing, card treatment, color usage, and typography by default —
  this does not need to be restated in every task.
- Icon set: **Tabler Icons**, used consistently everywhere.

| Token | Hex | Usage |
|---|---|---|
| `bg.primary` | `#0D0C14` | App background |
| `surface.primary` | `#16151F` | Card / surface background |
| `surface.secondary` | `#1E1D2A` | Elevated cards, modals, inputs |
| `border` | `#2A2838` | Borders, dividers, outlines |
| `accent.primary` | `#534AB7` | Buttons, active states, links |
| `accent.secondary` | `#6c4fd4` | Hover / pressed state |
| `accent.highlight` | `#b89eff` | Emphasis text, active icons |

---

## 4. Data Layer Rules

- **Mongoose nested `populate()` must be a single nested object**, never
  chained — chaining silently fails. Applies to `listPosts`, `getPost`,
  `sharePost`, and anywhere else a populated field itself needs a populated
  sub-field.
- **Cloudinary:** persist only `result.secure_url` (a plain string). Never
  store the full upload response object — it fails Mongoose `images` field
  validation.
- **Post like/reaction state** is persisted locally via `SharedPreferences`
  and merged with server data on load, so it survives logout/login. Don't
  replace this with a server-only source of truth without an explicit task.

---

## 5. Known Engineering Gotchas (read before you reintroduce these bugs)

- **Nested `PageView`:** a `PageView` inside another `PageView` steals
  horizontal swipes. Use a horizontal `ListView.builder` for the inner
  (e.g. image gallery) view instead.
- **CallScreen teardown:** `CallScreen` must null out every `CallService`
  callback (`onInitiated`, `onAnswered`, `onRejected`, `onEnded`,
  `onCancelled`, `onIncoming`, `onIceCandidate`) in `dispose()` via a
  `_teardownCallbacks()` method. `MessagesScreen` must re-call
  `_setupCallService()` after returning from `CallScreen`.
- **flutter_map tiles:** use `@2x` tile URLs directly — the `{r}` retina
  placeholder is not interpolated in `flutter_map` v6. Set
  `maxNativeZoom`/`maxZoom` to 19.

---

## 6. Working Conventions

- **Full file delivery by default** — complete, ready-to-use files, not
  diffs or snippets, unless a task says otherwise.
- Communication is brief and directive; interpret incremental instructions
  against prior project context rather than asking for full restatement.
- New screens match the Hire screen's design language without being told.

---

## 7. The Framework — How to Use docs/01–12

Every non-trivial task follows this loop, detailed in the numbered docs below.
Read the specific docs a task calls for — not the whole set every time.

| # | Doc | Covers |
|---|---|---|
| 01 | `docs/01-specification-first.md` | Never code before the spec (this file + feature table + Hire screen) is agreed |
| 02 | `docs/02-subagents-skills-hooks.md` | Which agent role owns which layer, reusable skills, git hooks |
| 03 | `docs/03-plan-task-breakdown.md` | How work is sliced per screen/feature into branch-sized tasks |
| 04 | `docs/04-exit-criteria-gates.md` | What must be true before a task is "done" |
| 05 | `docs/05-context-management.md` | What context to load per task, what to leave out |
| 06 | `docs/06-sandboxing-isolation.md` | Branch isolation, layer isolation, no cross-contamination |
| 07 | `docs/07-trajectory-review.md` | Plan-before-code review checkpoint |
| 08 | `docs/08-guardrails.md` | Hard rules the agent may never break |
| 09 | `docs/09-verification-loops.md` | Build/test/manual-check loop before PR |
| 10 | `docs/10-retrieval-stack.md` | Reading order — which docs/sections per task type |
| 11 | `docs/11-agentic-cicd.md` | CI pipeline, required checks |
| 12 | `docs/12-feedback-iteration-loop.md` | How review feedback loops back into the next task |

Also read:
- `README.md` — human-facing project overview and setup.
- `TASKBOARD.md` — the live, screen-by-screen task list. This is where actual
  work items, branch names, and acceptance criteria live.

---

## 8. The One Rule Above All Others

**Do not write code until the plan is approved.** Every task in `TASKBOARD.md`
ends with a "Before Coding Prompt" — run it, get a summary back, get explicit
approval, then implement. This is not bureaucracy; on a solo portfolio project
with no team lead safety net, the plan-review step is the only guardrail that
exists.
