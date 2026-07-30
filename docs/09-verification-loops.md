# 09 — Verification Loops

## The Loop

```
implement → run required checks → manually verify against spec →
  fix anything that fails → repeat until clean → open PR
```

This loop runs locally, before a PR exists — it is not a substitute for CI
(`docs/11-agentic-cicd.md`), it's what makes CI a formality rather than a
surprise.

## Required Checks Per Role

**Frontend Agent — before opening a PR:**
```
flutter analyze
flutter build   # or the platform-appropriate build command for the task
```
Then manually run the affected screen/interaction in a running app or
simulator and check it against the layout description in `TASKBOARD.md`.

**Backend Agent — before opening a PR:**
```
npm test
```
If seed/fixture data is involved, confirm it still loads without error.

**Signaling Agent — before opening a PR:**
Start the signaling server locally and manually run a call handshake smoke
test (initiate → answer → end) against a frontend build pointed at it.

## Boundary-Condition Verification

SkillLink has several places where correctness at an *exact* boundary
matters more than the average case — verify these explicitly, not just the
comfortable middle case:

- **Call state transitions:** verify teardown fires correctly whether a
  call ends via the End Call button, a remote hangup, or a connection
  failure — not just the button path.
- **Request status transitions:** a hire request or application moving
  Pending → Viewed → Accepted/Declined should be verified at each
  transition, including what the UI shows in the instant right after a
  transition (optimistic UI vs. confirmed state) for messaging's
  sending → sent → delivered → read chain.
- **Profile completion percentage:** verify it recalculates correctly at
  0%, at exactly 100%, and immediately after toggling a field that crosses
  a tab from incomplete to complete — not only after a full save.
- **Radius/geo search:** verify a post exactly at the radius boundary and
  one just outside it behave as expected, not just posts comfortably inside
  or outside the circle.

## Manual Screen Verification Checklist

For any UI task, before opening a PR, walk the screen and confirm:

- Loading state renders before data arrives.
- Error state renders on a simulated failed request.
- Empty state renders when the relevant list/feed is genuinely empty.
- The screen matches the Hire screen's visual language (spacing, cards,
  color tokens, icon set).
- No regression to gesture handling if the change touches anything near an
  image gallery / nested scrollable region (nested `PageView` gotcha).

## When a Check Fails

Fix, don't work around. A failing `flutter analyze` or `npm test` is never
addressed by suppressing the warning/test without understanding why it
failed — that's exactly the kind of shortcut that erodes the codebase on a
project with no second reviewer to catch it later.
