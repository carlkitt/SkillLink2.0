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

## Where CI Fits the Task Loop

```
TASKBOARD.md task → branch → local verification loop (docs/09) →
  push → CI runs → PR opened only once CI is green →
  trajectory review (docs/07) → merge to main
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
