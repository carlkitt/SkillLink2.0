# SkillLink2.0 — Code Review Best Practices

These guidelines are used by Qodo Merge to flag violations during `/review` and `/improve`.
Project stack: Flutter (frontend), Node.js/Express + MongoDB (backend), Socket.IO (real-time features).

## General
- Prefer clear, descriptive names over abbreviations (`userProfile`, not `usrPrf`).
- No commented-out code or leftover `print()` / `console.log()` debug statements in committed code.
- Keep functions focused on a single responsibility; flag functions doing more than one clear task.
- Avoid deeply nested conditionals (3+ levels) — suggest early returns or guard clauses instead.

## Flutter / Dart
- Widgets should be broken into smaller reusable components rather than one large `build()` method.
- Prefer `const` constructors wherever possible for performance.
- State management: flag any direct mutation of state outside the intended pattern (setState/Provider/Bloc — match whatever the file already uses).
- Navigation logic should not be duplicated across screens; centralize routes.
- Null safety: flag unnecessary use of `!` (force unwrap) where a null check would be safer.

## Node.js / Express Backend
- All routes handling user input must validate/sanitize that input before use.
- Async functions must have proper try/catch or `.catch()` handling — flag unhandled promise rejections.
- No sensitive data (API keys, DB credentials, tokens) hardcoded in source — must come from environment variables.
- Consistent error response shape across endpoints (e.g., `{ success, message, data }`).
- Flag any missing authentication/authorization checks on routes that modify user data.

## MongoDB
- Flag queries that could be N+1 (looping DB calls instead of batching/aggregation).
- Schema changes should be backward-compatible or flagged as breaking changes.
- Avoid unindexed queries on large collections where a clear index candidate exists.

## Socket.IO / Real-time
- Flag any socket event handlers that aren't cleaned up (missing `off()`/`disconnect` handling), as this risks memory leaks and duplicate listeners.
- Sensitive events should be scoped to authenticated/authorized rooms only.

## Security
- Flag any user-facing endpoint missing rate limiting or input validation.
- Flag string concatenation used to build DB queries (injection risk) instead of parameterized/ORM methods.

## Style
- Prefer async/await over raw `.then()` chains in new code.
- Keep PRs focused — flag if a PR mixes unrelated features/fixes (e.g., profile editing + navigation refactor) as a note, not a blocker.