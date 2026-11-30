# GitHub Copilot Repository Instructions

Follow the canonical repository guidelines in [AGENTS.md](../AGENTS.md) and, for infrastructure work, [infra/AGENTS.md](../infra/AGENTS.md).

## Non-Negotiable Rules

1. **Track work with `beans`**: Use the `beans` CLI (`beans prime` for usage, `beans list --json --ready` to find work) instead of ad-hoc todo lists. Commit updated `.beans/` files alongside code changes and validate with `beans check`.
2. **Never run live/mutating infrastructure commands**: Limit automated actions under `infra/` to edits, static checks (`pre-commit`, `fmt`, `validate`, `tflint`, `trivy`, `ansible-lint`), and read-only dry-runs (`terraform plan`, `ansible-playbook --check --diff`). Leave `apply`, `destroy`, and live playbook execution to the human operator.
3. **Follow scoped Conventional Commits**: Match `<type>(<scope>): <summary>` with allowed types `feat, fix, refactor, test, docs, build, ops, chore` (use `ops(ci):` or `chore(ci):` for CI changes) and canonical scopes listed in [AGENTS.md](../AGENTS.md).
4. **Verify before PR**: Run `beans check` and `pre-commit run --all-files`, and fill out [.github/PULL_REQUEST_TEMPLATE.md](PULL_REQUEST_TEMPLATE.md).
