# SkillLink — Agent/Developer Task Board

## Current Project Status

**Done (already implemented, per project documentation):**
- Core social feed, post detail, messaging, calling, profile, edit profile,
  my requests, nearby/map, create post, and auth screens
- Agentic dev framework (`CLAUDE.md`, `AGENTS.md`, `docs/01`–`12`)

**Current phase:** general polish and completion ahead of a fuller
portfolio presentation. Tasks below are structured as if each screen were
being (re)built or hardened from scratch — use them for new work, fixes,
and polish passes alike.

**Current stable branch:** `main`

**Rule for everyone (including solo sessions):**
`pull latest main → create feature branch → code → test → push branch →
open PR → self-review against this file → merge to main`
No one pushes directly to `main`.

---

## Backend Tasks

### Backend Task 1 — Auth & Schemas
**Owner:** Backend Agent
**Branch Name:** `feature/auth-and-schemas`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/auth-and-schemas
```

**Read First**
- `CLAUDE.md` (§4 Data Layer Rules)
- `README.md`
- `docs/01-specification-first.md`
- `docs/06-sandboxing-isolation.md`
- `docs/08-guardrails.md`

**Scope**
- User, Post, Comment, Conversation, Message, Request (application/hire)
  Mongoose schemas.
- `POST /auth/signup`, `POST /auth/login`, session/token issuance.
- Philippine phone number format validation server-side (mirrors the
  frontend guardrail — never trust client-side validation alone).

**Expected Files to Modify**
- `backend/models/User.js`, `Post.js`, `Comment.js`, `Conversation.js`,
  `Message.js`, `Request.js`
- `backend/routes/auth.js`
- `backend/tests/auth.test.js`

**Out of Scope**
Do not build:
- Frontend screens
- Post/comment population logic beyond schema definition (covered in
  Backend Task 2)
- Signaling server code

**Acceptance Criteria**
- All core schemas defined with correct relations/refs for later
  `populate()` use
- Invalid Philippine phone formats rejected server-side regardless of what
  the client sent
- Passwords/secrets never stored or logged in plaintext
- `npm test` passes

**Before Coding Prompt**
```
I am working on branch feature/auth-and-schemas.
Read CLAUDE.md (§4), README.md, docs/01-specification-first.md,
docs/06-sandboxing-isolation.md, and docs/08-guardrails.md.

Task: Define core Mongoose schemas and implement auth signup/login with
server-side Philippine phone validation.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Schema relations you will define
4. Validation and security plan
5. Acceptance criteria

Do not write code until approved.
```

---

### Backend Task 2 — Posts, Comments & Feed API
**Owner:** Backend Agent
**Branch Name:** `feature/posts-feed-api`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/posts-feed-api
```

**Start Condition:** Start after `feature/auth-and-schemas` is merged.

**Read First**
- `CLAUDE.md` (§4 Data Layer Rules — nested populate)
- `README.md`
- `docs/01-specification-first.md`
- `docs/09-verification-loops.md`

**Scope**
- `GET /posts`, `GET /posts/:id`, `POST /posts`, `POST /posts/:id/share`
- `POST /posts/:id/comments`, `POST /comments/:id/reply`,
  `POST /comments/:id/like`
- `GET /posts/nearby`, `GET /skills/trending`
- Nested `populate()` implemented as a single nested object everywhere a
  populated field itself needs a populated sub-field (`listPosts`,
  `getPost`, `sharePost`) — never chained.

**Expected Files to Modify**
- `backend/routes/posts.js`
- `backend/routes/comments.js`
- `backend/controllers/postController.js`
- `backend/tests/posts.test.js`

**Out of Scope**
Do not build:
- Frontend screens
- Messaging/socket endpoints (Backend Task 3)
- Request (hire/application) endpoints (Backend Task 4)

**Acceptance Criteria**
- A regression test explicitly covers the single-nested-populate pattern
  for `listPosts`, `getPost`, and `sharePost`
- `/posts/nearby` correctly filters by radius and skill category
- Comment replies nest correctly to arbitrary depth in the response shape
- `npm test` passes

**Before Coding Prompt**
```
I am working on branch feature/posts-feed-api.
Read CLAUDE.md (§4), README.md, docs/01-specification-first.md, and
docs/09-verification-loops.md.

Task: Implement the posts/comments/feed API, with correct single-nested
populate() usage throughout.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Populate structure you will use for each affected endpoint
4. Test plan (including the populate regression test)
5. Acceptance criteria

Do not write code until approved.
```

---

### Backend Task 3 — Messaging & Socket Foundation
**Owner:** Backend Agent
**Branch Name:** `feature/socket-foundation`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/socket-foundation
```

**Start Condition:** Start after `feature/auth-and-schemas` is merged.

**Read First**
- `CLAUDE.md` (§2 Architecture — Signaling Server isolation)
- `README.md`
- `docs/06-sandboxing-isolation.md`
- `docs/08-guardrails.md`

**Scope**
- `GET /conversations`, `GET /conversations/:id/messages`
- Socket.io events on the **Main Backend** for messaging (send/receive,
  presence, read receipts) — distinct from the Koyeb signaling server,
  which handles only the WebRTC call handshake.
- Message status lifecycle: sending → sent → delivered → read.

**Expected Files to Modify**
- `backend/routes/conversations.js`
- `backend/sockets/messageEvents.js`
- `backend/sockets/presence.js`
- `backend/tests/messaging.test.js`

**Out of Scope**
Do not build:
- The Koyeb signaling server itself (Backend Task 5)
- Frontend screens
- Call audio/video handling of any kind (peer-to-peer, not backend)

**Acceptance Criteria**
- Message status transitions are recomputed server-side, not trusted from
  client claims
- Presence updates correctly on connect/disconnect, including abrupt
  disconnects (not just clean logout)
- Messaging sockets are isolated from any WebRTC signaling namespace
- `npm test` passes

**Before Coding Prompt**
```
I am working on branch feature/socket-foundation.
Read CLAUDE.md (§2), README.md, docs/06-sandboxing-isolation.md, and
docs/08-guardrails.md.

Task: Implement conversations/messages REST endpoints and Main Backend
Socket.io events for messaging, presence, and read receipts.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Socket event/namespace plan
4. Message-status and presence integrity plan
5. Acceptance criteria

Do not write code until approved.
```

---

### Backend Task 4 — Requests API (Applications & Hire Requests)
**Owner:** Backend Agent
**Branch Name:** `feature/requests-api`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/requests-api
```

**Start Condition:** Start after `feature/posts-feed-api` is merged.

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md`
- `docs/08-guardrails.md` (never trust client-supplied authorization state)

**Scope**
- `POST /requests/apply` (Wanted-post application)
- `POST /requests/hire` (hire request against a Skill Showcase/Availability
  post)
- `GET /requests/applications?status=`, `GET /requests/hire?status=`
- `PATCH /requests/:id` (Viewed/Accepted/Declined transitions)

**Expected Files to Modify**
- `backend/models/Request.js`
- `backend/routes/requests.js`
- `backend/tests/requests.test.js`

**Out of Scope**
Do not build:
- Frontend screens
- Payment/escrow logic of any kind (not part of current scope)

**Acceptance Criteria**
- Status transitions are validated server-side (e.g. can't go directly from
  Pending to Declined without passing through the correct flow if the
  product spec requires Viewed first — confirm against `TASKBOARD.md`
  Frontend Task 7's card before assuming)
- A user cannot alter the status of a request they don't own or aren't the
  recipient of
- `npm test` passes

**Before Coding Prompt**
```
I am working on branch feature/requests-api.
Read CLAUDE.md, README.md, docs/01-specification-first.md, and
docs/08-guardrails.md.

Task: Implement the Requests API for applications and hire requests,
including status-transition endpoints.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Status-transition rules and authorization checks
4. Test plan
5. Acceptance criteria

Do not write code until approved.
```

---

### Backend Task 5 — Signaling Server (Koyeb)
**Owner:** Signaling Agent
**Branch Name:** `feature/signaling-server`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/signaling-server
```

**Read First**
- `CLAUDE.md` (§2 Architecture — Signaling Server row)
- `README.md`
- `docs/06-sandboxing-isolation.md`
- `docs/08-guardrails.md`

**Scope**
- Standalone Socket.io signaling server (deployed to Koyeb, isolated from
  the Main Backend process) handling only the call handshake: offer/answer/
  ICE candidate exchange.
- No REST endpoints; no data persistence beyond in-memory session/room
  state needed for the handshake.

**Expected Files to Modify**
- `signaling/server.js`
- `signaling/handlers/callHandshake.js`
- `signaling/tests/*`

**Out of Scope**
Do not build:
- Any Main Backend route or model
- Any TURN relay logic (Metered.ca integration is separate future work)
- Message persistence of any kind

**Acceptance Criteria**
- Runs as a fully separate process/deploy target from the Main Backend
- A manual handshake smoke test (initiate → answer → end) succeeds
- No call audio/video payload ever passes through this server — signaling
  messages only
- Tests pass

**Before Coding Prompt**
```
I am working on branch feature/signaling-server.
Read CLAUDE.md (§2), README.md, docs/06-sandboxing-isolation.md, and
docs/08-guardrails.md.

Task: Implement the standalone Socket.io signaling server for WebRTC call
handshake only, deployable independently to Koyeb.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Handshake event sequence you will implement
4. Isolation verification plan (confirming no coupling to Main Backend)
5. Acceptance criteria

Do not write code until approved.
```

---

---

## Frontend Tasks — One Per Screen

### Frontend Task 1 — Home Screen (Feed + Sidebars)
**Owner:** Frontend Agent
**Branch Name:** `feature/home-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/home-screen
```

**Start Condition:** Start only after `feature/auth-and-schemas` and
`feature/posts-feed-api` (backend) are merged to `main` — this screen reads
live from `GET /posts`, `GET /skills/trending`, and `GET /users/suggested`
and must not be built against invented response shapes.

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md`
- `docs/05-context-management.md`
- `docs/08-guardrails.md`
- `docs/10-retrieval-stack.md` (UI screen retrieval path)

**Scope**
Build/refine the three-column Home layout:
- Left sidebar: logo/wordmark, primary nav (Home/Nearby/Post/Messages/
  Profile) each with a Tabler icon, Home shown active/highlighted; footer
  pinned with avatar, name, "View profile" link, and a "…" overflow menu.
- Center feed — post card anatomy: header (avatar, bold name, verified
  badge, "SKILL" type pill, relative timestamp, "…" overflow), body text,
  purple-outlined skill-category pill, responsive image grid (single
  full-width or multi-image side-by-side), engagement summary row
  ("N people liked this" · "N comments · N shares"), four-action bar
  (Like/Comment/Share/Hire), and inline recent comment(s) with a
  "View all N comments" link — or a "Be the first to comment…" placeholder
  when there are none.
- Right sidebar widgets: Trending Skills (ranked tag + post-count list),
  People You May Know (avatar, name, role, Follow button), Recent Activity
  (with a "No recent activity" empty state).

**Use:**
- `GET /posts` (feed, paginated)
- `GET /skills/trending`
- `GET /users/suggested`
- `GET /activity/recent`

**Expected Files to Modify**
- `lib/screens/home/home_screen.dart`
- `lib/widgets/feed/post_card.dart`
- `lib/widgets/home/trending_skills_widget.dart`
- `lib/widgets/home/people_you_may_know_widget.dart`
- `lib/widgets/home/recent_activity_widget.dart`
- `lib/services/api_service.dart`

**Out of Scope**
Do not build:
- Post creation (separate task)
- Post Detail screen (separate task)
- Nearby/map screen
- Any change to like/reaction persistence logic beyond reading it correctly

**Acceptance Criteria**
- Three-column layout renders correctly on wide/desktop breakpoints and
  collapses sensibly on mobile widths
- Post card action bar counts reflect live server + `SharedPreferences`
  merged like-state, per `CLAUDE.md` §4
- Trending Skills, People You May Know, and Recent Activity all handle
  loading, error, and empty states
- Screen visually matches the Hire screen's spacing/card/color conventions
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/home-screen.
Read CLAUDE.md, README.md, docs/01-specification-first.md,
docs/05-context-management.md, docs/08-guardrails.md, and
docs/10-retrieval-stack.md.

Task: Build/refine the Home screen — left nav, center feed with full post
card anatomy, and right sidebar widgets (Trending Skills, People You May
Know, Recent Activity) — reading from the feed/skills/suggested/activity
APIs.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls you will use
4. Loading/error/empty state plan for each widget
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 2 — Nearby Screen (List + Map)
**Owner:** Frontend Agent
**Branch Name:** `feature/nearby-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/nearby-screen
```

**Start Condition:** Start only after `feature/auth-and-schemas` (backend)
and any geo-indexing on posts is merged to `main`.

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md`
- `docs/05-context-management.md`
- `docs/08-guardrails.md`
- `docs/09-verification-loops.md` (radius boundary verification)

**Scope**
- Header with screen title and the user's current coordinates.
- Filter panel: "Skill category" dropdown (default "All Skills"), "Radius
  (km)" numeric input (default 5), purple "Search" button.
- "Posts near you" list with a live count badge; each card shows avatar,
  name, coordinates, a WANTED/SKILL status badge, post text, skill tag pill.
- Map panel: radius circle around the user's location dot, clustered pin
  markers for nearby posts, local place labels, zoom-level indicator with a
  "Zoom in to see streets & barangays" hint, locate-me button (top-right).
- Use `@2x` tile URLs directly (flutter_map v6 `{r}` gotcha), set
  `maxNativeZoom`/`maxZoom` to 19, CartoDB Dark tiles via OpenStreetMap.

**Use:**
- `GET /posts/nearby?lat&lng&radiusKm&skill`
- `geolocator`/`geocoding` for current position

**Expected Files to Modify**
- `lib/screens/nearby/nearby_screen.dart`
- `lib/widgets/nearby/filter_panel.dart`
- `lib/widgets/nearby/nearby_post_card.dart`
- `lib/widgets/nearby/map_panel.dart`
- `lib/services/api_service.dart`
- `lib/lib/constants.dart` (map tile URL, zoom constants)

**Out of Scope**
Do not build:
- Post creation / location pinning (separate task)
- Any change to how posts are geo-indexed on the backend
- Isometric or non-map visualizations

**Acceptance Criteria**
- Changing radius or skill category updates both the list and the map
  cluster/radius overlay together, not just one
- A post exactly at the radius boundary and one just outside it behave
  correctly (see `docs/09` boundary-condition verification)
- Map tiles render correctly on retina devices (no broken `{r}` tile URLs)
- Locate-me button re-centers the map and updates the radius circle
- Loading and error states present for both list and map
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/nearby-screen.
Read CLAUDE.md, README.md, docs/01-specification-first.md,
docs/05-context-management.md, docs/08-guardrails.md, and
docs/09-verification-loops.md.

Task: Build the Nearby screen — filter panel, posts-near-you list, and map
panel with radius/cluster overlay — reading from GET /posts/nearby.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls and query params you will use
4. Boundary-condition test plan for the radius filter
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 3 — Create Post Screen
**Owner:** Frontend Agent
**Branch Name:** `feature/create-post-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/create-post-screen
```

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md` (post-type spec awareness)
- `docs/05-context-management.md`
- `docs/08-guardrails.md`

**Scope**
Two-column composer:
- Post type selector: 2×2 grid (Skill Showcase, Wanted Post, Announcement,
  Availability) + full-width Shop option below; Wanted Post and Shop show a
  count badge; selected type highlighted in purple.
- "Skills / tags" input with an add (+) button.
- "What are you sharing?" message textarea.
- Photos: gallery pick and camera capture paths, using `image_picker` +
  `flutter_image_compress`.
- Right panel — Location card: "No location required" by default; switches
  to a pinnable location picker only for Shop or Wanted Post types.
- Right panel — Preview card: live preview of the selected type pill and
  message text, updating as the user types.

**Use:**
- `POST /posts` (multipart or Cloudinary-pre-uploaded image URLs)
- Cloudinary upload — persist `secure_url` string only (`CLAUDE.md` §4)

**Expected Files to Modify**
- `lib/screens/post/create_post_screen.dart`
- `lib/widgets/post/post_type_selector.dart`
- `lib/widgets/post/location_picker_panel.dart`
- `lib/widgets/post/post_preview_panel.dart`
- `lib/services/api_service.dart`
- `lib/services/upload_service.dart`

**Out of Scope**
Do not build:
- Feed rendering of the created post (Home screen task)
- Post Detail screen
- Any change to which post types exist

**Acceptance Criteria**
- Location panel only requires/shows a picker for Shop and Wanted Post
  types; all other types show "No location required"
- Preview panel updates live as type/text change, with no perceptible lag
- Only `secure_url` strings are persisted for uploaded images, never the
  full Cloudinary response object
- Submitting with no post type selected is blocked with a clear inline
  error, not a silent failure
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/create-post-screen.
Read CLAUDE.md, README.md, docs/01-specification-first.md,
docs/05-context-management.md, and docs/08-guardrails.md.

Task: Build the Create Post screen — type selector, tags, photo upload,
conditional location panel, and live preview.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls and upload flow you will use
4. Per-post-type location behavior plan
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 4 — Messages Screen (List + Thread)
**Owner:** Frontend Agent
**Branch Name:** `feature/messages-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/messages-screen
```

**Start Condition:** Start only after `feature/socket-foundation` (backend)
is merged.

**Read First**
- `CLAUDE.md` (§2 State Management, §5 gotchas)
- `README.md`
- `docs/01-specification-first.md`
- `docs/06-sandboxing-isolation.md` (layer isolation — signaling vs backend)
- `docs/08-guardrails.md`
- `docs/09-verification-loops.md` (message status boundary verification)

**Scope**
Two-panel layout:
- Conversation list panel: search bar, filter tabs (All/Unread/Groups/
  Archived), scrollable list with avatar, name, last message preview, date.
- Conversation header: avatar, name, online/offline presence, voice call,
  video call, "…" overflow icons.
- Standard chat bubbles: incoming left-aligned, outgoing right-aligned in
  purple with a read-receipt indicator.
- Application Sent card: inline card for a Wanted-post application — icon,
  recipient, Pending badge, skill tag, View Request / View Post buttons.
- Hire Request cards: pinned top-right of the active conversation,
  summarizing pending hire requests tied to it, each with a Pending badge
  and View Request / View Post buttons.
- Composer bar: attachment icon, image icon, "Write a message…" field,
  emoji picker, send button.
- Optimistic send (message appears before server confirmation) with status
  ticks: sending → sent → delivered → read.

**Use:**
- `GET /conversations`
- `GET /conversations/:id/messages`
- Socket.io events for real-time send/receive/presence/read-receipts
- `WebSocketService`, `ConversationProvider`

**Expected Files to Modify**
- `lib/screens/messages/messages_screen.dart`
- `lib/widgets/messages/conversation_list.dart`
- `lib/widgets/messages/chat_bubble.dart`
- `lib/widgets/messages/application_sent_card.dart`
- `lib/widgets/messages/hire_request_card.dart`
- `lib/providers/conversation_provider.dart`
- `lib/services/websocket_service.dart`

**Out of Scope**
Do not build:
- Call screen itself (separate task) — only the header's call-launch icons
- Hire request creation flow (lives on the post/profile side)
- Backend socket event definitions (backend task)

**Acceptance Criteria**
- Message status ticks accurately reflect sending → sent → delivered →
  read, verified at each transition, not just the final state
- Hire Request and Application Sent cards reflect live server status
  (Pending/Viewed/Accepted/Declined), never a client-side guess
- Presence indicator ("Active now" / last seen) updates without requiring a
  screen reload
- Nested image/media galleries in a thread use a `ListView.builder`, not a
  `PageView`, to avoid the nested-swipe gotcha
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/messages-screen.
Read CLAUDE.md (§2, §5), README.md, docs/01-specification-first.md,
docs/06-sandboxing-isolation.md, docs/08-guardrails.md, and
docs/09-verification-loops.md.

Task: Build the Messages screen — conversation list, active thread with
chat bubbles, Application Sent and Hire Request cards, and the composer —
using ConversationProvider and WebSocketService.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Socket events and REST calls you will use
4. Message-status and presence update plan
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 5 — Profile Screen (Own + Other User)
**Owner:** Frontend Agent
**Branch Name:** `feature/profile-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/profile-screen
```

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md`
- `docs/08-guardrails.md`

**Scope**
- Cover photo banner with display name overlaid, notification bell (unread
  count) and settings gear icons top-right.
- Circular avatar overlapping the cover photo's bottom edge, display name,
  @handle, stats row (posts / followers / following).
- Bio line and location; action buttons: Edit Profile, My Requests (with a
  pending-count badge), Share Profile, red Logout button, "…" overflow.
- Tab navigation: All, About, Posts, Photos, Skills.
- Left-column info cards: Personal details (phone), Location ("Lives in
  …"), Skills (tag pills).
- Main column: Posts list highlighting a "Pinned post," reusing the same
  post-card action bar (Like/Comment/Share/Hire) as the Home feed.
- Own-profile vs. other-user-profile mode: tapping any other user opens
  their profile in the same screen, with owner-only actions (Edit Profile,
  Logout) hidden.

**Use:**
- `GET /users/:id`
- `GET /users/:id/posts`
- `POST /users/:id/follow` / `DELETE /users/:id/follow`

**Expected Files to Modify**
- `lib/screens/profile/profile_screen.dart`
- `lib/widgets/profile/profile_header.dart`
- `lib/widgets/profile/profile_info_cards.dart`
- `lib/widgets/profile/profile_tabs.dart`
- `lib/services/api_service.dart`

**Out of Scope**
Do not build:
- Edit Profile screen itself (separate task)
- My Requests screen itself (separate task)
- Follow-suggestion logic beyond the follow/unfollow action button

**Acceptance Criteria**
- Own-profile mode shows owner-only actions; other-user mode hides them and
  shows Follow/Message instead
- Pinned post is visually distinguished and always appears first in the
  Posts tab
- Post-card action bar in the Posts tab reuses the same component/behavior
  as the Home feed, not a re-implementation
- All tabs (About/Posts/Photos/Skills) handle empty states
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/profile-screen.
Read CLAUDE.md, README.md, docs/01-specification-first.md, and
docs/08-guardrails.md.

Task: Build the Profile screen for both own-profile and other-user modes,
including header, info cards, tabs, and the reused post-card component.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls you will use
4. Own-vs-other-user mode handling plan
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 6 — Edit Profile Screen
**Owner:** Frontend Agent
**Branch Name:** `feature/edit-profile-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/edit-profile-screen
```

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md`
- `docs/08-guardrails.md`
- `docs/09-verification-loops.md` (profile-completion boundary verification)

**Scope**
- Top bar: back arrow, centered "Edit Profile" title, purple "Save" button.
- Profile Completion bar: percentage label + progress bar, filling live as
  fields across all tabs are completed.
- Section tabs: Basic, Personal, Location, Education, Work & Skills.
- Basic tab: Full Name and Username text inputs.
- Photos: circular Profile Picture preview with "Upload Photo" button and a
  min-200×200px sizing hint; large Cover Photo preview with "Change Cover"
  overlay button and a recommended-1200×400 hint.
- Personal/Location/Education/Work & Skills tabs: fields per project
  documentation (education, employer, skills, interests, address).

**Use:**
- `GET /users/me`
- `PATCH /users/me`
- Cloudinary upload for profile/cover photos (`secure_url` only)

**Expected Files to Modify**
- `lib/screens/profile/edit_profile_screen.dart`
- `lib/widgets/profile/profile_completion_bar.dart`
- `lib/widgets/profile/edit_profile_tabs/*.dart`
- `lib/services/api_service.dart`
- `lib/services/upload_service.dart`

**Out of Scope**
Do not build:
- Profile screen itself (separate task)
- Any backend validation logic beyond calling the existing update endpoint
- Account deletion / password change (not part of this screen's scope
  unless explicitly added)

**Acceptance Criteria**
- Completion percentage recalculates live as any field across any tab is
  filled in, not only on Save — verified at 0%, at exactly 100%, and at the
  moment a tab crosses from incomplete to complete
- Save button persists all tabs' data in one call, not per-tab
- Photo uploads respect Cloudinary `secure_url`-only persistence
- Leaving the screen with unsaved changes prompts the user rather than
  silently discarding them
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/edit-profile-screen.
Read CLAUDE.md, README.md, docs/01-specification-first.md,
docs/08-guardrails.md, and docs/09-verification-loops.md.

Task: Build the Edit Profile screen — tabbed form, live completion bar, and
photo upload — using GET/PATCH /users/me.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls you will use
4. Completion-percentage calculation and live-update plan
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 7 — My Requests Screen
**Owner:** Frontend Agent
**Branch Name:** `feature/my-requests-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/my-requests-screen
```

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md`
- `docs/08-guardrails.md`

**Scope**
- Top bar: back arrow, "My Requests" title, refresh icon.
- Two top-level tabs — Applications and Hire Requests — each with a count
  badge.
- Status filter pills beneath tabs: Pending, Viewed, Accepted, Declined.
- Request card: requester avatar/name/@handle/relative timestamp, Pending
  status badge, "Applied for post" label with a WANTED type badge and the
  linked post's title, the relevant skill tag, the application message
  text, and a status pill (e.g. APPLIED) with an expand chevron.

**Use:**
- `GET /requests/applications?status=`
- `GET /requests/hire?status=`
- `PATCH /requests/:id` (accept/decline, for Hire Requests received)

**Expected Files to Modify**
- `lib/screens/requests/my_requests_screen.dart`
- `lib/widgets/requests/request_card.dart`
- `lib/widgets/requests/status_filter_pills.dart`
- `lib/services/api_service.dart`

**Out of Scope**
Do not build:
- Hire request / application creation flows (live on post/profile side)
- Messages screen's Hire Request / Application Sent cards (separate,
  though they should read from the same underlying data model)

**Acceptance Criteria**
- Status filter pills correctly narrow each tab's list independently
- Tab and filter counts match live server counts, not a cached guess
- Expanding a request card shows full detail without navigating away
- Zero-result states are explicit per filter combination, not a blank list
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/my-requests-screen.
Read CLAUDE.md, README.md, docs/01-specification-first.md, and
docs/08-guardrails.md.

Task: Build the My Requests screen — Applications/Hire Requests tabs with
status-pill filtering — using the requests API.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls and query params you will use
4. Empty/zero-result state plan per filter
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 8 — Post Detail Screen
**Owner:** Frontend Agent
**Branch Name:** `feature/post-detail-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/post-detail-screen
```

**Read First**
- `CLAUDE.md` (§4 Data Layer — nested populate rule)
- `README.md`
- `docs/01-specification-first.md`
- `docs/08-guardrails.md`

**Scope**
Two-column layout:
- Top bar: back arrow, "Post" title.
- Left column — post card: header (avatar, name, @handle, timestamp,
  verified badge, type tag), body text, attached image grid, skill-category
  pill, four-icon action bar (Like/Comment/Share/Hire) with live counts.
- Right column — Comments panel: "Comments (N)" header, full thread with
  replies visually nested beneath their parent (indent + connecting line),
  each comment showing avatar/name/@handle/text/timestamp/Like/Reply links.
- "Write a comment…" input with send button pinned at the bottom of the
  comments panel.

**Use:**
- `GET /posts/:id` (must use single-nested `populate()`, per `CLAUDE.md` §4)
- `POST /posts/:id/comments`
- `POST /comments/:id/reply`
- `POST /comments/:id/like`

**Expected Files to Modify**
- `lib/screens/post/post_detail_screen.dart`
- `lib/widgets/post/comment_thread.dart`
- `lib/widgets/post/comment_composer.dart`
- `lib/services/api_service.dart`

**Out of Scope**
Do not build:
- Post creation (separate task)
- Home feed rendering (separate task)
- Backend comment/reply schema or population logic changes (flag if the
  existing `getPost` populate needs a change; don't silently rework it)

**Acceptance Criteria**
- Replies render visually nested with correct indent/connecting-line depth,
  including at 2+ levels of nesting if the data supports it
- Like/Reply actions on any comment update that comment's state without a
  full-thread reload
- The action bar's counts match the same live counts shown on the Home
  feed's version of this post
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/post-detail-screen.
Read CLAUDE.md (§4), README.md, docs/01-specification-first.md, and
docs/08-guardrails.md.

Task: Build the Post Detail screen — full post card plus a nested threaded
comments panel with a composer, reading from GET /posts/:id.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls you will use
4. Nested-reply rendering approach
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 9 — Call Screen (Voice & Video)
**Owner:** Frontend Agent
**Branch Name:** `feature/call-screen`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/call-screen
```

**Start Condition:** Start only after `feature/messages-screen` and the
signaling server foundation are merged.

**Read First**
- `CLAUDE.md` (§2 Architecture, §5 gotchas — CallScreen teardown)
- `README.md`
- `docs/01-specification-first.md`
- `docs/06-sandboxing-isolation.md` (peer media never through the servers)
- `docs/09-verification-loops.md` (call state boundary verification)

**Scope**
Full-screen, minimal call UI for both voice and video:
- Top bar: collapse/minimize chevron top-left, centered call-type title
  (e.g. "Voice Call").
- Center: caller's circular avatar with a pulsing purple ring animation,
  caller's name beneath it.
- Status text below the name reflecting call state (ringing / connecting /
  connected).
- Control row: Mute, Speaker, Keypad, More — each a circular icon button
  with a text label.
- End Call button: separate, larger circular red button with a glow effect
  and hang-up icon, placed below the control row.
- `CallScreen` nulls out every `CallService` callback (`onInitiated`,
  `onAnswered`, `onRejected`, `onEnded`, `onCancelled`, `onIncoming`,
  `onIceCandidate`) in `dispose()` via `_teardownCallbacks()`.
- `MessagesScreen` re-calls `_setupCallService()` after returning from
  `CallScreen`.

**Use:**
- `flutter_webrtc` for peer media (direct P2P, never through Main Backend
  or Signaling Server)
- Socket.io signaling events via `WebSocketService` for handshake only

**Expected Files to Modify**
- `lib/screens/call/call_screen.dart`
- `lib/services/call_service.dart`
- `lib/screens/messages/messages_screen.dart` (re-setup call on return)

**Out of Scope**
Do not build:
- Signaling server event handlers (backend/signaling task)
- TURN server integration (noted future work, separate task)
- Group calling of any kind

**Acceptance Criteria**
- Ending a call via the End Call button, a remote hangup, and a connection
  failure all correctly trigger `_teardownCallbacks()` — all three paths
  verified individually, not just the happy path
- `MessagesScreen` successfully re-establishes call capability after
  returning from a completed call, verified by placing a second call in the
  same session
- Video call correctly falls back to audio-only UI state if video fails to
  establish, without crashing the screen
- No call audio/video is ever routed through the Main Backend or Signaling
  Server
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/call-screen.
Read CLAUDE.md (§2, §5), README.md, docs/01-specification-first.md,
docs/06-sandboxing-isolation.md, and docs/09-verification-loops.md.

Task: Build the Call screen (voice + video) with correct CallService
callback teardown/re-setup, using flutter_webrtc for peer media and
Socket.io only for signaling.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Signaling events and WebRTC calls you will use
4. Teardown/re-setup verification plan (all three end paths)
5. Acceptance criteria

Do not write code until approved.
```

---

### Frontend Task 10 — Authentication Screens (Login / Signup)
**Owner:** Frontend Agent
**Branch Name:** `feature/auth-screens`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/auth-screens
```

**Start Condition:** Start only after `feature/auth-and-schemas` (backend)
is merged.

**Read First**
- `CLAUDE.md`
- `README.md`
- `docs/01-specification-first.md`
- `docs/08-guardrails.md` (Philippine phone validation guardrail)

**Scope**
- App entry point: login and signup screens.
- User-friendly, field-level error handling (not just a generic failure
  toast).
- Philippine phone number validation on sign-up (and login, if phone-based)
  tailored to the app's initial target market.
- Successful signup routes into the Profile Completion Flow.

**Use:**
- `POST /auth/login`
- `POST /auth/signup`
- `AuthProvider`

**Expected Files to Modify**
- `lib/screens/auth/login_screen.dart`
- `lib/screens/auth/signup_screen.dart`
- `lib/providers/auth_provider.dart`
- `lib/utils/ph_phone_validator.dart`
- `lib/services/api_service.dart`

**Out of Scope**
Do not build:
- The Profile Completion Flow's actual multi-step form (Edit Profile task)
- Password reset flow, unless explicitly added as its own task
- Backend auth/session logic (backend task)

**Acceptance Criteria**
- Philippine phone number validation rejects invalid formats with a clear,
  field-level message, and accepts valid formats without false negatives
- Login and signup both show field-level errors (not just a generic toast)
  for invalid input, expired session, or server error cases
- Successful signup transitions the user into the Profile Completion Flow
- Session state populates `AuthProvider` correctly on both login and signup
- `flutter analyze` and `flutter build` pass

**Before Coding Prompt**
```
I am working on branch feature/auth-screens.
Read CLAUDE.md, README.md, docs/01-specification-first.md, and
docs/08-guardrails.md.

Task: Build the Login and Signup screens with Philippine phone number
validation and field-level error handling, using AuthProvider.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls you will use
4. Phone validation rules and error-message plan
5. Acceptance criteria

Do not write code until approved.
```

---

---

## Team Lead / Shared Task

### Basic CI
**Owner:** Backend Agent or whoever is reviewing
**Branch Name:** `feature/basic-ci`

**Start Command**
```
git checkout main
git pull origin main
git checkout -b feature/basic-ci
```

**Read First**
- `docs/11-agentic-cicd.md`
- `docs/09-verification-loops.md`

**Scope**
Add GitHub Actions CI for pull requests: backend `npm test`, frontend
`flutter analyze` + `flutter build`. Trigger on `pull_request` → `main` and
`push` → `main`.

**Expected Files to Modify**
- `.github/workflows/ci.yml`
- `README.md` (CI badge/note only if added)

**Out of Scope**
Do not build: deployment automation, SSH deploy, Docker registry,
Kubernetes, or anything involving production secrets in CI.

**Acceptance Criteria**
- CI runs on PRs; backend tests and frontend analyze/build both run; PR
  shows pass/fail status.

**Before Coding Prompt**
```
I am working on branch feature/basic-ci.
Read docs/11-agentic-cicd.md and docs/09-verification-loops.md.

Task: Add GitHub Actions CI (backend npm test, frontend flutter
analyze/build) only.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. Trigger conditions
4. Acceptance criteria

Do not write code until approved.
```

---

## Suggested Work Plan — Backend Leads Every Phase

Backend starts first, always. No frontend screen branch is opened until the
backend endpoint(s) it depends on are merged to `main` — this is enforced
by each frontend task's **Start Condition** above, not just a suggestion
here.

**Phase 0 — Backend Foundation (blocks everything else)**
- Backend Agent: `feature/auth-and-schemas`
- Nothing else starts until this merges — every other task, frontend or
  backend, depends on the core schemas and auth existing.

**Phase 1 — Backend continues; first frontend screens unblock**
- Backend Agent: `feature/posts-feed-api`
- Frontend Agent: `feature/auth-screens` (only needs `auth-and-schemas`,
  already merged)

**Phase 2 — Core content screens**
- Backend Agent: `feature/socket-foundation`, `feature/requests-api`
- Frontend Agent: `feature/home-screen`, `feature/create-post-screen`,
  `feature/post-detail-screen`, `feature/nearby-screen` (all now unblocked
  by `posts-feed-api`)

**Phase 3 — Messaging, requests, and profile depth**
- Backend Agent: `feature/signaling-server`
- Frontend Agent: `feature/messages-screen` (needs `socket-foundation`),
  `feature/my-requests-screen` (needs `requests-api`),
  `feature/profile-screen`, `feature/edit-profile-screen`

**Phase 4 — Calling and polish**
- Frontend Agent: `feature/call-screen` (needs `signaling-server` and
  `messages-screen` merged)
- Shared: `feature/basic-ci`, polish passes per `docs/12`

**Rule of thumb:** if a frontend task's "Use:" section names an endpoint,
treat that endpoint's backend task as a hard Start Condition even if it
isn't spelled out in this plan — check the frontend task's own Start
Condition line before opening the branch.

---

## Trello Card Format

Use this format for every Trello/board card:
```
Title
[Feature name]

Owner
Frontend Agent / Backend Agent / Signaling Agent

Branch
feature/branch-name

Read First
[Docs the agent must read before writing a spec]

Scope
What is included.

Out of Scope
What must not be built.

Acceptance Criteria
What must be true before PR review.

Required Checks
Commands that must pass.

PR Target
main
```

---

## Required Checks Per Role

**Frontend Agent** — before opening PR:
```
flutter analyze
flutter build
```
Also manually check the screen/interaction against its `TASKBOARD.md` entry.

**Backend Agent** — before opening PR:
```
npm test
```
If seed/fixture data is involved, confirm it still loads without error.

**Signaling Agent** — before opening PR:
Manual call-handshake smoke test (initiate → answer → end) against a local
frontend build.

**Everyone** — after opening/updating a PR:
Greptile reviews automatically (see `docs/11-agentic-cicd.md`). Resolve or
explicitly acknowledge every comment before requesting merge — it's part of
the exit gate (`docs/04-exit-criteria-gates.md`), not optional feedback. If
a PR predates Greptile being installed, trigger a review manually with an
`@greptileai` comment.

---

## Team Rule

Every PR must answer:
- What did you build?
- What files changed?
- What tests/checks did you run?
- What is still out of scope?
- Did you follow `CLAUDE.md`?
- Are all Greptile comments resolved or explicitly acknowledged?