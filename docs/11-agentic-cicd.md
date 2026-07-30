# 11 — Agentic CI/CD

## Scope of "Agentic" CI Here

SkillLink is solo-owned with no team lead, so CI's job is to be the
automatic version of the checks in `docs/09-verification-loops.md` — a
second, unbypassable pass, not a full deployment pipeline. Keep it that
scoped; deployment automation is explicitly out of scope for now (see Out
of Scope below).

## Minimum CI Pipeline

Trigger: `pull_request` → `main`, `push` → `main`.

```yaml
# .github/workflows/ci.yml (shape, not literal final file)
on:
  pull_request:
    branches: [main]
  push:
    branches: [main]

jobs:
  backend:
    steps:
      - npm install
      - npm test

  frontend:
    steps:
      - flutter pub get
      - flutter analyze
      - flutter build   # platform-appropriate target
```

## What CI Must Catch

- Backend: `npm test` failures — including any test covering the
  single-nested-`populate()` pattern, since that's the most likely
  regression to reappear silently (`CLAUDE.md` §4).
- Frontend: `flutter analyze` warnings/errors, and a failing build.
- A PR must show a clear pass/fail status before merge is considered.

## Out of Scope for CI (for now)

- Deployment automation to Render or Koyeb.
- Any server SSH deploy step.
- Docker registry / container publishing.
- Kubernetes or any orchestration layer.
- Production secrets living in CI config — CI uses test/dummy credentials
  only; never wire production Cloudinary, MongoDB Atlas, or auth secrets
  into a CI job.

If a future task explicitly asks for `feature/cicd-deployment`, it gets its
own scoped task in `TASKBOARD.md` rather than being folded into basic CI.

## AI PR Review — Greptile

CI (above) catches build/test failures. It does not catch design drift,
security gaps, or the kind of nuanced full-codebase issue a solo project has
no second engineer to spot. **Greptile fills that gap** and is treated as a
required part of the PR gate, not an optional nicety.

- Installed as a GitHub App on the repo; reviews every PR automatically the
  moment it opens.
- **Rules source:** point Greptile's custom-rules setting at
  `docs/08-guardrails.md` — the hard rules in that file (design tokens,
  single-nested `populate()`, Cloudinary `secure_url`-only, CallScreen
  teardown, PH phone validation, layer isolation) become things it actively
  checks the diff against, not just documentation an agent might skip.
- Unlike the CI build/test job, Greptile reads full-codebase context — it
  can flag a frontend change that silently breaks a backend contract, or a
  new screen that doesn't match the Hire screen's design language, even
  when the diff alone looks fine.
- **Trigger manually** with an `@greptileai` comment on any PR (useful for
  PRs opened before Greptile was installed, or for a re-review after
  pushing fixes).
- If Claude Code or another agent is doing the implementation, it can pull
  and resolve Greptile's inline comments directly and re-request review —
  loop until comments are resolved rather than merging past them.

**Required for merge:** every open Greptile comment is either resolved or
explicitly acknowledged with a reason in the PR thread before merge — the
same standard `docs/04-exit-criteria-gates.md` Gate 3 already holds human
review to.

```
TASKBOARD.md task → branch → local verification loop (docs/09) →
  push → CI runs + Greptile reviews the PR →
  PR opened/updated only once CI is green and Greptile comments are
  resolved → trajectory review (docs/07) → merge to main
```

CI going red after a PR is opened is treated the same as a local check
failing — fix on the branch, don't merge around it.

## Team Rule (still applies solo)

Every PR answers, in its description:
- What did you build?
- What files changed?
- What tests/checks did you run (and did CI confirm them)?
- What is still out of scope?
- Did you follow `CLAUDE.md`?
- Are all Greptile comments resolved or explicitly acknowledged?