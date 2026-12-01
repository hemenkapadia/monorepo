---
# monorepo-d710
title: Harden ci-quality-gates.yml to resolve all jactionlint findings
status: completed
type: task
priority: normal
created_at: 2026-11-30T07:21:28Z
updated_at: 2026-12-01T07:09:53Z
parent: monorepo-f3lh
---

Resolve all 28 jactionlint findings in .github/workflows/ci-quality-gates.yml: pin all actions to full commit SHAs, set persist-credentials: false on actions/checkout, add timeout-minutes to all jobs, and add workflow concurrency limits.

## Checklist
- [x] Pin all GitHub Actions to full commit SHAs with version comments
- [x] Add persist-credentials: false to all actions/checkout steps
- [x] Add timeout-minutes to all 7 jobs
- [x] Add top-level concurrency block with cancel-in-progress
- [x] Verify jactionlint exits 0 with zero findings

## Summary of Changes

- Hardened `.github/workflows/ci-quality-gates.yml`: pinned all 8 GitHub Actions (14 usages) to verified 40-character commit SHAs with version comments, added `persist-credentials: false` to all 6 `actions/checkout` steps, set `timeout-minutes` on all 7 jobs, and added top-level `concurrency` with `cancel-in-progress: true`.
- Verified `jactionlint --strict-exit` exits `0` with zero findings (28 -> 0).
