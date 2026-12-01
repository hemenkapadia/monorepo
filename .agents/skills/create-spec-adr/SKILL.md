---
name: create-spec-adr
description: >-
  Use this skill at the start of a multi-file feature, milestone, epic,
  workflow change, new domain, or durable architectural decision to draft a
  lightweight spec under docs/specs/ or an ADR under docs/adr/, and then open
  confirmed GitHub issue(s) (or a direct bean for small tasks/bugs).
---

# Create Spec / ADR & Route Work (`create-spec-adr`)

Stage 1 of the agentic workflow. Use this skill to align on design and scope before decomposing tasks or writing implementation code.

## 1. Decide Scope & Tracking Target

| Work Scope | Design Artifact | Work Intake Target |
| :--- | :--- | :--- |
| Milestone, epic, feature, or architectural change | Spec (`docs/specs/`) and/or ADR (`docs/adr/`) | **GitHub Issue(s)** via `gh issue create` (after explicit user confirmation), then decomposed via [intake-github-issue](../intake-github-issue/SKILL.md) |
| Small task, routine chore, or localized bug | None needed | **`beans` task/bug directly** (no GitHub issue required) |

If the work is a small `task` or `bug`, create a bean directly (`beans create --json ... -t task|bug -s todo`) and proceed to [implement-bean](../implement-bean/SKILL.md).

## 2. Draft the Spec or ADR

### Lightweight Spec (`docs/specs/`)
1. Copy [docs/specs/TEMPLATE.md](../../../docs/specs/TEMPLATE.md) to `docs/specs/<YYYY-MM-DD>-<short-slug>.md`.
2. Fill in Context, Goals, Non-Goals, Proposed Approach, Safety/Secrets/Rollback Considerations, and Acceptance & Verification Criteria.
3. Keep it concise (1-2 pages); link to existing docs instead of pasting implementation code.

### Architecture Decision Record (`docs/adr/`)
1. Inspect `docs/adr/` to pick the next 4-digit sequence number (`NNNN`).
2. Copy [docs/adr/TEMPLATE.md](../../../docs/adr/TEMPLATE.md) to `docs/adr/<NNNN>-<short-slug>.md`.
3. Fill in Status (`Proposed` -> `Accepted` once approved), Date, Context, Decision, Consequences, and Alternatives Considered.

## 3. Review Design with User

Present the drafted Spec and/or ADR to the user and iterate until approved. **Do not create GitHub issues or start coding before user review.**

## 4. Create GitHub Issue(s) for Larger Scope (Explicit Confirmation Required)

Once the Spec/ADR is approved and the work represents a **milestone, epic, feature, or architectural change**:

1. Draft one or more GitHub issue titles and bodies covering the planned scope.
2. **Always include the relative path(s) to the Spec and/or ADR** (e.g., `docs/specs/YYYY-MM-DD-<slug>.md`, `docs/adr/NNNN-<slug>.md`) inside the issue body so Stage 2 (`intake-github-issue`) has full authoritative design context.
3. Because this repository is **public**, show the exact proposed issue title(s), labels, and body to the user and **obtain explicit confirmation** before posting.
4. Create the confirmed GitHub issue(s):
   ```bash
   gh issue create \
     --title "<concise title>" \
     --label "intake" \
     --body "<body linking docs/specs/... and/or docs/adr/...>"
   ```
5. Update the Spec/ADR metadata header with the resulting GitHub issue `#<number>`.

## 5. Next Stage

Hand off the created GitHub issue number(s) to [intake-github-issue](../intake-github-issue/SKILL.md) to plan the `beans` hierarchy and dependency graph.
