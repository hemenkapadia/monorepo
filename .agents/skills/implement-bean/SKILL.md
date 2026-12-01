---
name: implement-bean
description: >-
  Use this skill to execute work tracked in beans. Accepts an explicit Bean ID
  (monorepo-xxxx) or no argument to select the next unblocked ready bean,
  implements the change, runs task-level functional validation, and updates the
  bean state.
---

# Implement a Bean (`implement-bean`)

Stage 3 of the agentic workflow. `beans` is the ultimate source of truth for what work needs to be done and in what order.

## Step 1: Select the Target Bean

- **If a Bean ID was provided** (`monorepo-xxxx`):
  ```bash
  beans show --json <bean-id>
  ```
  Verify it is not blocked by incomplete dependencies and is an actionable type (`task`, `bug`, or single-step `feature` — `epic` and `milestone` containers should be executed via their child beans).
- **If no Bean ID was provided**:
  ```bash
  beans list --json --ready
  ```
  `beans list --ready` does not exclude container types (`milestone`, `epic`, or multi-child `feature` beans created in `todo` status). **Before ranking by priority**, filter the ready results down to actionable types only (`task`, `bug`, or single-step `feature` beans that have no child beans — verify children via `beans query` if needed):
  ```bash
  beans query --json '{ beans(filter: { status: ["todo"], isBlocked: false, type: ["task", "bug", "feature"] }) { id title type priority children { id } } }'
  ```
  Exclude any `feature` with non-empty `children`, then pick the highest-priority actionable bean (`critical` > `high` > `normal` > `low`). If multiple equal-priority actionable beans exist, confirm the selection with the user before starting.

## Step 2: Prepare Branch & Move Bean to `in-progress`

1. Confirm you are **not** on `main` (`git branch --show-current`). If on `main`, create or switch to a descriptive feature/fix branch first.
2. Mark the bean `in-progress`:
   ```bash
   beans update --json <bean-id> -s in-progress
   ```
3. Read any referenced Spec (`docs/specs/...`), ADR (`docs/adr/...`), parent bean, or domain instructions (such as [infra/AGENTS.md](../../../infra/AGENTS.md)) before editing files.

## Step 3: Implement Within Safety Boundaries

- Follow [AGENTS.md](../../../AGENTS.md) and any directory-level `AGENTS.md` files.
- Keep edits tightly scoped to the active bean's checklist and goals.
- **Never** execute live/state-mutating infrastructure commands (`terraform apply`, `terraform destroy`, `terraform state` mutations, live `ansible-playbook` without `--check`, host-modifying SSH commands) without explicit human approval.
- Check off bean checklist items (`- [ ]` -> `- [x]`) as each step finishes:
  ```bash
  beans update --json <bean-id> \
    --body-replace-old "- [ ] <item>" \
    --body-replace-new "- [x] <item>"
  ```

## Step 4: Task-Level Functional Validation

Before marking the bean `completed`, verify that the implemented change actually works within allowed autonomy boundaries:

- **Code / scripts / docs / skills**: Run applicable unit tests, scripts, schema/YAML validators, link checks, and static linters.
- **Infrastructure (`infra/`)**: Run static validators (`terraform fmt -check`, `terraform validate`, `tflint`, `trivy`, `packer fmt -check`, `ansible-lint`) and, when local environment permits, **read-only dry-runs** (`terraform plan`, `ansible-playbook ... --check --diff`). Document any live post-merge operator verification steps instead of executing them.
- **Cross-bean / end-to-end validation**: For multi-task features/epics, broader integration validation is tracked in its own `--blocked-by` validation bean and executed once all implementation beans complete.

## Step 5: Complete Bean & Hand Off to Verification

1. Confirm zero unchecked `- [ ]` items remain in the bean.
2. Append `## Summary of Changes` (or `## Reasons for Scrapping` if scrapped) and mark `completed`:
   ```bash
   beans update --json <bean-id> -s completed \
     --body-append "## Summary of Changes

   - Concise bullet summary of changes and validation performed."
   ```
3. Run quick bean integrity validation:
   ```bash
   beans check
   ```
4. If all child beans of a parent `feature` or `epic` are now complete, check whether the parent bean should also be updated.
5. Offer follow-up beans for any non-urgent deferred work discovered during implementation.
6. Proceed to [verify-pr-readiness](../verify-pr-readiness/SKILL.md) before committing and opening a PR.
