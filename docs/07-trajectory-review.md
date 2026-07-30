# 07 — Trajectory Review

## What "Trajectory" Means Here

Trajectory review is checking not just the final diff, but the *path* an
agent took to get there — did it read the right docs, propose a plan, get
approval, then implement roughly what it proposed? On a solo-owned project
this substitutes for the peer-review a team would normally provide.

## The Before Coding Prompt

Every task in `TASKBOARD.md` ends with a literal prompt block, structured as:

```
I am working on branch <branch-name>.
Read <task-specific doc list>.

Task: <one-sentence restatement of scope>.

Before coding, summarize:
1. What you understand
2. Files you expect to modify
3. API calls you will use (if any)
4. <task-specific point — e.g. loading/error state plan, timing approach>
5. Acceptance criteria

Do not write code until approved.
```

This prompt is run verbatim at the start of every task, no exceptions for
perceived simplicity. The five-part summary is the trajectory checkpoint —
it surfaces misunderstandings before they're baked into code.

## Reviewing the Summary

Before approving, check the summary against the task's actual Scope/Out of
Scope in `TASKBOARD.md`:

- Does "what you understand" match the task's intent, or has the agent
  drifted toward a broader/narrower interpretation?
- Do the listed files roughly match "Expected Files to Modify"? A
  significant mismatch is a reason to ask a clarifying question before
  approving, not to approve and correct later.
- Does the API-call list respect layer isolation (`docs/06`)?
- For UI tasks: does the summary reference the Hire screen or the relevant
  layout section, or does it read like the agent is about to freelance a
  new visual pattern?

## Mid-Task Trajectory Checks

For any task spanning multiple files or more than one sitting, re-anchor
before resuming: restate the approved plan back before continuing
implementation, rather than assuming full recall of an approval given
earlier in a long session.

## Post-Task Trajectory Review

Before opening a PR, compare the actual diff to the approved plan:

- Anything built that wasn't in the plan → justify it explicitly in the PR
  description or remove it.
- Anything in the plan that didn't get built → either finish it or update
  the PR description to say why it's deferred, so it isn't silently lost.

## Why This Matters More Here Than on a Team Project

There is no team lead double-checking scope in real time. The Before Coding
Prompt and the plan-vs-diff comparison are doing the job a second engineer
would normally do on review. Treat skipping them as equivalent to skipping
code review entirely, not as an optional formality.

Greptile (`docs/11-agentic-cicd.md`) is the closest thing this project has
to an actual second reviewer — it reads full-codebase context, not just the
diff, and checks the PR against `docs/08-guardrails.md` directly. It
complements trajectory review, it doesn't replace it: Greptile catches
things the diff reveals (a broken contract, a design-token violation), while
trajectory review catches things only the *plan* reveals (a task that
quietly grew past its approved scope).