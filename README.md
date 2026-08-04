# SkillLink

**Community Skills Marketplace & Social Platform**
Flutter/Dart mobile application — `com.skilllink.app`

SkillLink connects skilled workers (electricians, plumbers, web developers,
tutors, and other tradespeople/freelancers) with people nearby who need those
services — while layering in social features (posts, likes, comments,
sharing, messaging, voice/video calling) so the app feels like a living
community rather than a plain listings directory.

This repo also runs on an explicit **agentic development framework**
(`CLAUDE.md` / `AGENTS.md` + `docs/01`–`12`) so that AI coding agents working
on the project stay consistent, spec-first, and reviewable — see
[Working With AI Agents](#working-with-ai-agents) below.

---

## Problem It Solves

- Local skilled workers lack an easy, low-cost way to advertise services to
  nearby customers.
- People searching for a specific skill ("electrician near me") have no
  single place combining discovery, communication, and trust-building.
- Job-board apps are transactional and impersonal — SkillLink adds a social
  layer so workers build a visible reputation and community presence.

## Target Users

- Skilled workers / service providers advertising availability.
- Customers/clients looking for local, community-vetted talent.
- General users who want a social feed layered on a practical marketplace.

---

## Tech Stack

### Frontend — Dart / Flutter (iOS + Android)

| Package | Purpose |
|---|---|
| `flutter_webrtc` | Real-time voice/video calling |
| `socket_io_client` | WebSocket signaling client |
| `flutter_map` (^6.1.0) + `latlong2` | Interactive maps for worker discovery |
| `geolocator`, `geocoding` | Location services, address resolution |
| `image_picker`, `flutter_image_compress` | Media capture and upload compression |
| `permission_handler` | Camera / mic / location runtime permissions |
| `shared_preferences` | Local UI state (e.g. post like state) |

### Backend — Node.js (Express)

- MongoDB + Mongoose ODM
- Socket.io — real-time messaging and WebRTC signaling
- Cloudinary SDK — image upload and hosting

### Hosting

- **Render** — main Express/MongoDB API
- **Koyeb** — dedicated Socket.io WebRTC signaling server (free persistent
  WebSocket support)
- **Map tiles** — CartoDB Dark tiles via OpenStreetMap (no API key required)
- **TURN (future work)** — Metered.ca, to relay the ~15% of calls that can't
  establish a direct P2P connection on restrictive networks

---

## Architecture

Three deliberately isolated layers, configured via a single `AppConfig`
class with separate base URLs:

1. **Main Backend (Render)** — auth, posts, profiles, uploads.
2. **Signaling Server (Koyeb)** — call handshake only, via Socket.io.
3. **Peer Media (WebRTC, direct)** — actual call audio/video, peer-to-peer.

State management is Provider-based (`AuthProvider`, `ConversationProvider`)
with singleton services (`WebSocketService`, `GlobalMessageListener`,
`BackgroundService`). `GlobalMessageListener` initializes once in
`_HomeWrapperState.initState()`.

---

## Screens

| Screen | Summary |
|---|---|
| **Home** | Three-column feed — nav sidebar, post feed, contextual widgets (Trending Skills, People You May Know, Recent Activity) |
| **Nearby** | Filterable local post list + live map with radius/cluster overlay |
| **Create Post** | Two-column composer — post type, tags, photos, conditional location panel, live preview |
| **Messages** | Conversation list + thread, with inline Application Sent and Hire Request cards |
| **Profile** | Own/other profile — cover, avatar, stats, tabs (All/About/Posts/Photos/Skills) |
| **Edit Profile** | Tabbed profile editor with a live completion-percentage bar |
| **My Requests** | Applications sent + Hire Requests received, filterable by status |
| **Post Detail** | Full post + threaded comments panel |
| **Call** | Full-screen voice/video call UI |
| **Auth** | Login/signup with Philippine phone number validation |

Full layout detail for each screen lives in `TASKBOARD.md`, one task block per
screen.

---

## Setup

### Prerequisites

- Flutter SDK, configured for iOS and Android targets
- Node.js + npm
- MongoDB instance (local or Atlas)
- Cloudinary account (image upload credentials)
- Render account (backend hosting) and Koyeb account (signaling server)

### Backend

```bash
cd backend
npm install
# configure env vars: Mongo connection string, Cloudinary credentials, auth secrets
```

#### Seeding sample data

For local development, run:

```bash
npm run seed
```

This populates sample users, posts, comments, requests, conversations, and messages into the local development database.

Deploy the Express/Mongoose API to Render. Deploy the Socket.io signaling
server separately to Koyeb — keep it isolated from the main API process.

### Frontend

```bash
flutter pub get
```
Set the Render backend URL and Koyeb signaling URL inside `AppConfig`.

---

## Working With AI Agents

This project uses a structured agentic-development framework so AI coding
agents (Claude Code, Cursor, etc.) produce consistent, reviewable work on a
solo-owned codebase with no team-lead safety net:

- **`CLAUDE.md`** / **`AGENTS.md`** — canonical agent instructions (kept in
  sync with each other).
- **`docs/01`–`12`** — the framework itself: spec-first development,
  subagent roles, task breakdown, exit criteria, context management,
  sandboxing, trajectory review, guardrails, verification loops, retrieval
  order, CI, and the feedback/iteration loop.
- **`TASKBOARD.md`** — the live task list. Every task specifies scope, out
  of scope, acceptance criteria, and a "Before Coding Prompt" that must be
  run and approved before any code is written.

Start any AI-assisted session by pointing the agent at `CLAUDE.md`.

---

## Known Engineering Gotchas

- Mongoose nested `.populate()` must be a single nested object, not chained
  — chaining silently fails (`listPosts`, `getPost`, `sharePost`).
- A `PageView` nested inside another `PageView` steals horizontal swipes —
  use a `ListView.builder` for the inner view.
- Always persist Cloudinary's `secure_url` string only, never the full
  response object.
- `CallScreen` must null out all `CallService` callbacks in `dispose()`;
  `MessagesScreen` must re-call `_setupCallService()` after returning from a
  call.
- `flutter_map` v6 does not interpolate the `{r}` retina placeholder — use
  `@2x` tile URLs directly.

---

## Status

Currently in a general polish and completion phase ahead of a fuller
portfolio presentation. Shared publicly as a work-in-progress to support
Carl's job search.
