---
name: create-pr
description: >-
  Use this skill after verify-pr-readiness has passed to draft a scoped
  Conventional PR title and populated PR description from
  .github/PULL_REQUEST_TEMPLATE.md, confirm with the user, push the branch,
  and create the GitHub Pull Request via gh CLI.
---

# Draft & Create Pull Request (`create-pr`)

Stage 5 of the agentic workflow. Run this skill only after [verify-pr-readiness](../verify-pr-readiness/SKILL.md) has passed.

## Step 1: Verify Preconditions

```bash
git branch --show-current
git status -sb
git log --oneline main..HEAD
```

Confirm:
- Current branch is **not** `main`.
- Working tree is clean (all code, doc, and `.beans/` updates are committed).
- At least one commit exists ahead of `main`.
- [verify-pr-readiness](../verify-pr-readiness/SKILL.md) checks passed for the latest commit.

If uncommitted changes or failed checks exist, stop and resolve them first.

## Step 2: Gather Context & Draft PR Content

Inspect the branch commits, diff summary, and touched `.beans/` files:

```bash
git diff --stat main...HEAD
git diff --name-only main...HEAD -- .beans/
```

Draft:
1. **PR Title**: Must satisfy [.github/workflows/ci-quality-gates.yml](../../../.github/workflows/ci-quality-gates.yml) (`amannn/action-semantic-pull-request`):
   - Format: `<type>(<scope>): <concise summary>`
   - Allowed types: `feat`, `fix`, `refactor`, `test`, `docs`, `build`, `ops`, `chore` (note: use `ops(ci):` or `chore(ci):`, never `ci(...)`).
2. **PR Body**: Populate every section of [.github/PULL_REQUEST_TEMPLATE.md](../../../.github/PULL_REQUEST_TEMPLATE.md):
   - Concise summary of what changed and why
   - Linked `monorepo-xxxx` Bean ID(s)
   - Linked Spec (`docs/specs/...`), ADR (`docs/adr/...`), and/or GitHub Issue (`Closes #<num>` if appropriate)
   - Beans & Process checklist status
   - Exact verification commands run and their outcomes (from `verify-pr-readiness`)
   - Safety confirmation (no live infra mutations, no secrets/state committed)
   - Manual post-merge operator commands (or `None`)

## Step 3: Confirm with User Before Pushing or Submitting

Present the complete drafted PR to the user:
- Source branch -> target base branch (`main`)
- Exact PR Title
- Full PR Body
- Mode: **Draft PR (`--draft`)** *(recommended default)* or Ready for Review

**Wait for explicit user confirmation before running `git push` or `gh pr create`.**

## Step 4: Push Branch & Create PR via `gh`

Once confirmed by the user:

```bash
BRANCH=$(git branch --show-current)
git push -u origin "$BRANCH"

gh pr create \
  --base main \
  --title "<type>(<scope>): <concise summary>" \
  --body-file <path-to-body-or-heredoc> \
  --draft
```

*(Omit `--draft` only if the user explicitly asks to open it directly as ready for review.)*

## Step 5: Report PR URL & Next Stage

Return the created Pull Request URL and remind the user to:
- Verify that remote CI quality gates ([ci-quality-gates.yml](../../../.github/workflows/ci-quality-gates.yml)) pass on GitHub.
- Trigger a GitHub Copilot (or human) code review on the PR if desired, and invoke [resolve-pr-review](../resolve-pr-review/SKILL.md) to evaluate and address any review feedback before final approval and merge.
