# 04 — Exit Criteria & Gates

## The Gate Model

A task moves through three gates before it's considered done. Each gate is a
hard stop — an agent does not proceed past a failed gate by explaining why
it should be fine.

```
Gate 1: PLAN APPROVED  →  Gate 2: BUILD VERIFIED  →  Gate 3: REVIEW PASSED
   (docs/01, docs/07)         (docs/09)                  (docs/07, docs/12)
```

## Gate 1 — Plan Approved

- The task's "Before Coding Prompt" has been run.
- The agent's summary covers: what it understands, files it expects to
  modify, API calls it will use, and its acceptance-criteria understanding.
- Explicit approval received before the first line of implementation code.

No exceptions — including for changes that look trivial. A one-line copy
change to a Hire Request card's status label still confirms the plan first,
because "trivial" changes are exactly where design-system drift creeps in
unnoticed.

## Gate 2 — Build Verified

Per subagent role:

- **Frontend Agent:** `flutter analyze` clean, `flutter build` (or
  platform-appropriate build command) passes, and the screen/interaction is
  manually checked in a running app against the layout description in
  `TASKBOARD.md`.
- **Backend Agent:** `npm test` passes; if the task touches seed/fixture
  data, confirm it still loads without error.
- **Signaling Agent:** signaling server starts cleanly and a manual
  call-handshake smoke test (initiate → answer → end) succeeds.

## Gate 3 — Review Passed

Every task's acceptance criteria are checked literally, one by one — not
"looks right overall." Specifically verify:

- Every item in **Scope** is present.
- Nothing in **Out of Scope** was touched.
- The diff matches (or reasonably extends) **Expected Files to Modify** —
  unexpected files changed is a flag, not an automatic fail, but it must be
  explained.
- Design-consistency check against the Hire screen (`docs/02`'s
  `design-match` skill) for any UI task.
- Empty/loading/error states are present where the screen's spec implies
  they should be (e.g. Recent Activity empty state, My Requests zero-result
  filter state).
- Every Greptile comment on the PR is resolved or explicitly acknowledged
  with a reason (`docs/11-agentic-cicd.md`) — this is Gate 3's automated
  second opinion and carries the same weight as a manual finding.

## Screen-Specific Exit Criteria Examples

- **Nearby Screen:** radius search actually narrows the "Posts near you"
  list and the map cluster overlay simultaneously — not just one of the two.
- **Messages Screen:** Hire Request and Application Sent cards reflect live
  server status (Pending/Viewed/Accepted/Declined), not a client-side guess.
- **Call Screen:** ending a call from either the End Call button or an
  external event (remote hangup, ICE failure) both correctly invoke
  `_teardownCallbacks()` — verify both paths, not just the happy path.
- **Edit Profile:** the completion percentage bar recalculates live as each
  tab (Basic/Personal/Location/Education/Work & Skills) is filled in, not
  only on save.

## When a Gate Fails

Fix and re-run the same gate — do not skip ahead. If Gate 2 fails
repeatedly for the same reason, that's a signal the plan at Gate 1 was
incomplete; loop back to `docs/01-specification-first.md` rather than
patching around it.