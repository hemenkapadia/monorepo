# ADR-0001: Agentic Software Development Workflow

- **Status**: Accepted
- **Date**: 2026-11-29
- **Related Bean ID**: `monorepo-f3lh`

## Context

This monorepo manages homelab infrastructure (`infra/terraform`, `infra/ansible`, `infra/packer`), setup scripts (`scripts/`), and is designed to expand into `apps/`, `helm/`, and `cicd/`. Previously, repository standards were enforced only through local pre-commit hooks, with no structured agent instructions, no git-native task tracker, no design/decision templates, and no remote CI quality gates.

We want to enable safe, repeatable agentic software development across multiple AI coding tools without tying the repository to a single vendor or exposing live homelab infrastructure to autonomous state mutations.

## Decision

1. **Tool-agnostic instruction core with thin adapters**:
   - Maintain root [AGENTS.md](../../AGENTS.md) and scoped domain overrides (starting with [infra/AGENTS.md](../../infra/AGENTS.md)) as the single source of truth.
   - Provide thin, non-duplicating pointers for Claude Code ([CLAUDE.md](../../CLAUDE.md)) and GitHub Copilot ([.github/copilot-instructions.md](../../.github/copilot-instructions.md)), plus cross-tool-safe lowercase `verb-noun` progressive skills under `.agents/skills/` (`create-spec-adr`, `intake-github-issue`, `implement-bean`, `manage-beans`, `verify-pr-readiness`, `create-pr`, `resolve-pr-review`, `onboard-domain`).
2. **`beans` as primary git-native work tracker**:
   - Use `beans` ([.beans.yml](../../.beans.yml), prefix `monorepo-`) as the ultimate source of truth for execution order, dependencies, and status alongside code in git.
   - Use GitHub Issues for larger planned scope (milestones, epics, features, architectural changes linked to Specs/ADRs) and optional web-UI intake; intake into `beans` is strictly on-demand via `intake-github-issue` (zero automatic polling on this public repo) and plans the bean dependency graph without starting coding.
   - Enforce `beans check`, `no-commit-to-branch`, sensitive-file blocking (`scripts/check-sensitive-files.py`), and agent doc/skill/link validation (`scripts/check-agent-docs.py`) in [.pre-commit-config.yaml](../../.pre-commit-config.yaml) so secrets and broken metadata never enter git history.
3. **Strict non-destructive autonomy boundary for `infra/`**:
   - Agents autonomously edit files, run static checks, and run local read-only dry-runs (`terraform plan`, `ansible-playbook --check --diff`).
   - All state-mutating or live homelab executions (`terraform apply`/`destroy`, live `ansible-playbook`, node bootstrapping) require explicit human execution/approval.
4. **Spec-lite / Plan-first workflow & static CI gates**:
   - Use `docs/specs/` for multi-file features/changes and `docs/adr/` for durable architectural choices, bidirectionally linked to `beans` IDs.
   - Enforce offline-safe static quality gates on PRs via path-filtered GitHub Actions ([.github/workflows/ci-quality-gates.yml](../../.github/workflows/ci-quality-gates.yml)).

---

## Operating Workflow

Every stage maps to a dedicated lowercase `verb-noun` skill under `.agents/skills/` with explicit human confirmation gates between planning, implementation, and shipping:

```text
1. create-spec-adr ──▶ 2. intake-github-issue ──▶ 3. implement-bean ──▶ 4. verify-pr-readiness ──▶ 5. create-pr (Draft)
   (Design & Scope)       (Plan Bean Graph)         (Code & Validate)      (All Local Checks)        (Push & Open PR)
                                                                                                           │
                                                                                           [Human triggers Copilot review]
                                                                                                           ▼
                                                       [Push fixes + re-request review] ◀── 6. resolve-pr-review (loop)
                                                                                                           │
                                                                                                (0 unresolved threads)
                                                                                                           ▼
                                                                                 [Human resolves, approves & merges in UI]
```

Supporting skills: [manage-beans](../../.agents/skills/manage-beans/SKILL.md) (backlog grooming, roadmaps, user-gated archiving) and [onboard-domain](../../.agents/skills/onboard-domain/SKILL.md) (adding future `apps/`, `helm/`, `cicd/` domains).

### Stage 1: Design & Scope (`create-spec-adr`)

Skill: [.agents/skills/create-spec-adr/SKILL.md](../../.agents/skills/create-spec-adr/SKILL.md)

- **Milestones, epics, features, or architectural changes**: Draft a lightweight Spec ([docs/specs/TEMPLATE.md](../specs/TEMPLATE.md)) and/or ADR ([docs/adr/TEMPLATE.md](./TEMPLATE.md)) and review it with the human maintainer. Once approved, confirm before opening one or more GitHub issues via `gh issue create` that link the exact Spec/ADR path(s) in the issue body.
- **Small tasks, chores, or localized bugs**: Create a `beans` task/bug directly (no GitHub issue required) and jump straight to Stage 3.

### Stage 2: Issue Intake & Dependency Planning (`intake-github-issue`)

Skill: [.agents/skills/intake-github-issue/SKILL.md](../../.agents/skills/intake-github-issue/SKILL.md)

- **On-demand & explicit input only**: Because this repository is public, **no automatic polling or unattended execution is enabled**. Always pass an explicit GitHub issue number/URL (or ask for a read-only listing first).
- **Untrusted input defense**: Inspect `author.login` / `authorAssociation`, treat public issue text as untrusted data, and read any linked Spec/ADR as authoritative context.
- **Plan only (no coding)**: Deduplicate against `.beans/`, then decompose the work into a confirmed `beans` hierarchy (`milestone` -> `epic` -> `feature` -> `task` / `bug`) with `--parent` and `--blocked-by` dependency edges.
- **Cross-bean validation**: For multi-task features or epics, append a final **"Functional / Integration Validation"** child task bean marked `--blocked-by` all implementation child tasks.

### Stage 3: Implementation & Task-Level Validation (`implement-bean`)

Skill: [.agents/skills/implement-bean/SKILL.md](../../.agents/skills/implement-bean/SKILL.md)

- **`beans` is the source of truth** for what work is ready and in what order. Invoke `implement-bean` with a specific `monorepo-xxxx` ID or with no argument to select the next unblocked bean from `beans list --json --ready`.
- Always work on a feature/fix branch (never `main`; enforced by `no-commit-to-branch`).
- Keep the active bean's checklist updated (`- [ ]` -> `- [x]`) as work progresses.
- Run **task-level functional validation** inline before completing the bean (unit tests, script checks, static validators, or read-only dry-runs like `terraform plan` / `ansible-playbook --check --diff`).
- Before marking `completed`, confirm zero unchecked items remain, append `## Summary of Changes`, and validate with `beans check`.

### Stage 4: Pre-Commit & Pre-PR Verification (`verify-pr-readiness`)

Skill: [.agents/skills/verify-pr-readiness/SKILL.md](../../.agents/skills/verify-pr-readiness/SKILL.md)

Runs all quality and security gates **without pushing or creating a PR**:

| Gate | Enforced Where | What It Checks |
| :--- | :--- | :--- |
| **Branch & scope hygiene** | `no-commit-to-branch` (pre-commit) + `verify-pr-readiness` | Blocks commits to `main`; flags out-of-scope modified/untracked files |
| **Sensitive & stateful file guard** | `block-sensitive-files` (pre-commit + CI) + secret detectors | Blocks `*.tfstate*`, real `*.tfvars`, `.env*`, `*.pem`, `*.key`, SSH private keys, AWS creds |
| **Beans integrity & completeness** | `beans-check` (pre-commit) + `verify-pr-readiness` | Validates `.beans.yml`, zero broken/cyclic links, zero unchecked todos, `## Summary of Changes`, `.beans/` committed with code |
| **Agent docs, skills & links** | `check-agent-docs` (pre-commit + CI) | Validates lowercase `verb-noun` skill frontmatters and all relative Markdown links |
| **Commit conventions & linters** | [.pre-commit-config.yaml](../../.pre-commit-config.yaml) + [ci-quality-gates.yml](../../.github/workflows/ci-quality-gates.yml) | Scoped Conventional Commits (`feat, fix, refactor, test, docs, build, ops, chore`), YAML/JSON/TOML/XML, ShellCheck, Terraform, Packer, Ansible |
| **Local read-only dry-runs** | Local only (`infra/`) | `terraform plan`, `ansible-playbook ... --check --diff` |

> **Live-infrastructure boundary**: Agents never run `terraform apply`, `terraform destroy`, live `ansible-playbook`, or host bootstrapping autonomously. Document exact post-merge commands for the human operator instead.

### Stage 5: Draft & Submit Pull Request (`create-pr`)

Skill: [.agents/skills/create-pr/SKILL.md](../../.agents/skills/create-pr/SKILL.md)

1. Confirms Stage 4 passed, working tree is clean, and branch != `main`.
2. Drafts a scoped Conventional PR title (satisfying `ci-quality-gates.yml`) and populates [.github/PULL_REQUEST_TEMPLATE.md](../../.github/PULL_REQUEST_TEMPLATE.md) with linked `monorepo-xxxx` bean IDs, Spec/ADR/GitHub Issue references, verification results, safety confirmation, and manual post-merge steps.
3. Obtains **explicit user approval**, then pushes the branch and opens the Pull Request via `gh pr create` (defaulting to `--draft` so review rounds happen before marking ready).

### Stage 6: Human-Initiated PR Review Resolution Loop (`resolve-pr-review`)

Skill: [.agents/skills/resolve-pr-review/SKILL.md](../../.agents/skills/resolve-pr-review/SKILL.md)

1. After the human manually triggers a GitHub Copilot (or human) code review in the GitHub UI, the human invokes `resolve-pr-review`.
2. The agent fetches unresolved, non-outdated review threads via `gh api graphql`, surfaces reviewer identity (`author.login`), treats comment text as untrusted public-repo input, and evaluates each suggestion against local code and conventions.
3. The agent presents a triage table (recommend fix, alternative fix, or decline/defer) and waits for **explicit human approval**.
4. Approved fixes are tracked in `beans`, implemented within safety boundaries, re-verified via `verify-pr-readiness`, committed alongside `.beans/`, and pushed after human confirmation.
5. **Thread resolution stays strictly human-controlled in the GitHub UI.** The human resolves threads and re-triggers Copilot review as needed until no feedback remains, then approves and merges the PR in the GitHub UI (and executes any post-merge live `infra/` commands locally).

---

## Consequences

### Positive
- Consistent agent behavior across Antigravity, Claude Code, Copilot, and future tools with zero duplicated rule text.
- Full work history, dependencies, and roadmaps live in git alongside code and remain accessible offline.
- Clear blast-radius protection for live homelab infrastructure.
- Extensible onboarding checklist (`.agents/skills/onboard-domain/SKILL.md`) ready for future `apps/`, `helm/`, and `cicd/` domains.

### Trade-offs / Risks
- Requires contributors and agents to keep `.beans/` updated in commits; mitigated by `agent-guardrails.md`, PR checklist, and local `beans check` pre-commit hook.
- Remote GitHub-hosted CI runners cannot reach the homelab hypervisor or run `beans check` without installing the binary; mitigated by running `beans check` and read-only dry-runs locally while enforcing offline-safe static checks in CI.

## Alternatives Considered

- **Vendor-specific instructions only**: Rejected to avoid lock-in and duplicated policy files across tools.
- **GitHub Issues only (no `beans`)**: Rejected because agents work more reliably with offline, git-tracked, structured markdown/JSON work items committed alongside code.
- **Autonomous `terraform apply` / live `ansible-playbook` in dev**: Rejected to prevent unintended mutations against physical homelab servers and local hypervisor state.
