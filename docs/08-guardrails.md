# 08 — Guardrails

Hard rules. An agent does not negotiate these away because a task seems to
call for it — if a task genuinely conflicts with a guardrail, the guardrail
wins and the conflict is flagged, not resolved by breaking the rule.

## Design Guardrails

- Dark theme, purple accent, Tabler Icons — always. No screen ships in a
  light theme or a different icon set, including new responsive/desktop
  layouts.
- Every new screen matches the Hire screen's design language (spacing, card
  treatment, color usage, typography) without being told per-task.
- Use the design tokens from `CLAUDE.md` §3 by name/hex — no ad hoc colors
  introduced for "just this one screen."

## Data & Security Guardrails

- Never persist Cloudinary's full upload response object — `secure_url`
  string only.
- Never chain Mongoose `.populate()` calls on fields that themselves need a
  nested populate — single nested object only.
- Never log or persist raw phone numbers, auth tokens, or Cloudinary
  credentials in plaintext outside their intended secure fields.
- Philippine phone number validation on sign-up/login is a guardrail, not a
  nice-to-have — do not relax or bypass it for "easier testing" in a way
  that ships.
- Never trust a client-supplied value for anything that determines a hire
  request's, application's, or post's authorization state — recompute or
  re-validate server-side.

## Architectural Guardrails

- Never route call audio/video through the Main Backend or the Signaling
  Server — peer-to-peer only, signaling server handles handshake alone.
- Never hardcode a backend or signaling URL outside `AppConfig`.
- Never duplicate `GlobalMessageListener` initialization outside
  `_HomeWrapperState.initState()`.

## Scope Guardrails

- Never expand a task's scope mid-implementation without flagging it and
  getting the plan re-approved (`docs/07-trajectory-review.md`).
- Never touch files outside a task's "Expected Files to Modify" list
  without explaining why in the PR.
- Never work directly on `main`.

## User-Trust Guardrails

- Empty states are guardrails, not polish — a screen that can plausibly
  have zero results (Recent Activity, My Requests filters, Nearby search)
  must define one rather than rendering a blank or broken-looking view.
- Status displayed to the user (Pending/Viewed/Accepted/Declined, call
  connecting/connected, message sending/sent/delivered/read) must always
  reflect actual server/connection state — never a hardcoded or assumed
  value used to make a screen "look done."

## What Happens on a Guardrail Violation

Any guardrail violation found in review is treated as a Gate 3 failure
(`docs/04-exit-criteria-gates.md`) regardless of how small — it goes back
for a fix, not a follow-up ticket.
