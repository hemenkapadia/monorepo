# Repository Agent Guardrails

These invariants apply across every task in this repository (see root [AGENTS.md](../../AGENTS.md) for full details):

1. **Non-destructive infrastructure boundary**: Never run `terraform apply`, `terraform destroy`, `terraform state` mutations, live `ansible-playbook` (without `--check`), or host-modifying SSH commands without explicit human approval. Stick to edits, static validation, and read-only dry-runs (`terraform plan`, `ansible-playbook --check --diff`).
2. **Track all work in `beans`**: Use `beans` instead of ephemeral todo lists (run `beans prime` if you need CLI syntax). Ensure an active bean exists before starting work, update `- [ ]` -> `- [x]` as tasks finish, add `## Summary of Changes` before marking `completed`, and commit `.beans/` updates alongside code changes. Only run `beans archive` or `beans delete` when explicitly asked.
3. **Commit & preflight discipline**: Never commit directly to `main`. Format every commit as `<type>(<scope>): <summary>` using allowed types (`feat`, `fix`, `refactor`, `test`, `docs`, `build`, `ops`, `chore`) and canonical scopes from `AGENTS.md`. Run `beans check` and applicable `pre-commit` hooks before finishing.
