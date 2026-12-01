## Summary

<!-- Briefly describe what changed and why. -->

- **Bean ID(s)**: `monorepo-xxxx`
- **Spec / ADR / GitHub Issue** *(optional)*: <!-- e.g., docs/specs/..., docs/adr/..., Closes #123 -->

## Beans & Process Checklist

- [ ] Active bean checklist items are all checked off (`- [x]`) and `## Summary of Changes` is populated
- [ ] Updated `.beans/` file(s) are committed alongside code/doc changes
- [ ] `beans check` passed locally

## Verification & Checks Run

<!-- List the exact checks run via verify-pr-readiness and their outcome (e.g., pre-commit run --all-files, terraform plan, ansible-playbook --check --diff). -->

- [ ] `pre-commit run --all-files` passed (including `beans-check`, `block-sensitive-files`, `check-agent-docs`)
- [ ] Branch & scope hygiene verified (`main..HEAD` commits follow scoped Conventional Commits; no out-of-scope files modified)
- [ ] Relevant domain static checks / read-only dry-runs completed (attach summary below if applicable)

```text
<!-- Optional: paste concise check or dry-run output -->
```

## Safety Confirmation

- [ ] No live infrastructure or state mutations were executed autonomously (`terraform apply`/`destroy`, live `ansible-playbook`, host SSH modifications)
- [ ] No secrets, private keys, `.env` files, real `*.tfvars`, or `*.tfstate*` files are included

## Manual Post-Merge Steps (Human Operator)

<!-- List any exact commands the human operator should run after merge (or write "None"). -->

- None
