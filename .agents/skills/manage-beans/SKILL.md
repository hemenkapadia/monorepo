---
name: manage-beans
description: >-
  Use this skill for beans backlog management, querying, reprioritizing,
  editing parent/dependency relationships, generating roadmaps, checking bean
  integrity, or archiving completed beans when explicitly requested by the user.
---

# Manage Beans Backlog & Roadmaps (`manage-beans`)

Reference playbook for maintaining the git-tracked `beans` issue store ([.beans.yml](../../../.beans.yml), prefix `monorepo-`) outside of active implementation.

## 1. Prime & Inspect Backlog

- Print the full `beans` CLI, body-edit, etag, and GraphQL reference:
  ```bash
  beans prime
  ```
- Inspect active and ready work:
  ```bash
  beans list --json                      # All beans
  beans list --json --ready              # Unblocked, actionable beans
  beans list --json -t bug -s todo       # Filter by type and status
  beans list --json -S "<keyword>"       # Full-text search
  beans show --json <id> [id...]         # Full details
  ```
- Advanced relationship queries via GraphQL:
  ```bash
  beans query --json '{ beans(filter: { excludeStatus: ["completed", "scrapped"], isBlocked: false }) { id title status type priority } }'
  ```

## 2. Structure Hierarchy & Dependencies

- **Hierarchy (`--parent <id>`)**: `milestone` -> `epic` -> `feature` -> `task` / `bug`.
- **Dependencies**: Prefer `--blocked-by <id>` when creating dependent work (`--blocking <id>` when this bean blocks an existing one).
- **Priorities (`-p` / `--priority`)**: `critical`, `high`, `normal`, `low`, `deferred`.
- **Statuses (`-s` / `--status`)**: `draft`, `todo`, `in-progress`, `completed`, `scrapped`.
- **Concurrency safety**: Use `--if-match` etags when updating concurrently:
  ```bash
  ETAG=$(beans show <id> --etag-only)
  beans update --json <id> --if-match "$ETAG" ...
  ```

## 3. Integrity Check & Roadmaps

- Validate `.beans.yml` configuration, broken links, self-references, and circular dependencies:
  ```bash
  beans check
  ```
- Generate a Markdown roadmap from milestones and epics:
  ```bash
  beans roadmap
  beans roadmap --include-done
  ```
- Interactive terminal view (for humans): `beans tui`.

## 4. User-Gated Cleanup & Standalone Commits

- **Archive / delete only on explicit user request**:
  ```bash
  beans archive
  ```
- Commit standalone backlog, triage, roadmap, or archive changes using the `beans` scope:
  ```text
  chore(beans): <concise summary>
  ```
- To begin executing a bean, use [implement-bean](../implement-bean/SKILL.md).
