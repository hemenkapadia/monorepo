#!/usr/bin/env python3
"""Block sensitive files, Terraform state, and secret key material from commits.

Designed to run both as a pre-commit local hook (receiving file paths as argv)
and standalone during agent verification (scanning staged + tracked git files).
"""

from __future__ import annotations

import fnmatch
import pathlib
import subprocess
import sys

# Pre-existing dev example tfvars already tracked in git before hook adoption.
ALLOWLIST = {
    "infra/terraform/environments/dev/kvm/terraform.laptop-kvm.tfvars",
}

FORBIDDEN_GLOBS = (
    "*.tfstate",
    "*.tfstate.*",
    "*.pem",
    "*.key",
    "id_rsa",
    "id_rsa.*",
    "id_ed25519",
    "id_ed25519.*",
    ".env",
    ".env.*",
    "*.tfvars",
    "*.tfvars.json",
)

ALLOWED_GLOBS = (
    "*.tfvars.example",
    "*.tfvars.json.example",
    ".env.example",
    "*.pub",
)


def is_sensitive(rel_path: str) -> str | None:
    norm = pathlib.PurePosixPath(rel_path.replace("\\", "/")).as_posix()
    while norm.startswith("./"):
        norm = norm[2:]
    if norm in ALLOWLIST:
        return None

    parts = norm.split("/")
    name = parts[-1]

    if "terraform.tfstate.d" in parts:
        return "Terraform workspace state directory (terraform.tfstate.d/)"

    if any(fnmatch.fnmatch(name, pat) for pat in ALLOWED_GLOBS):
        return None

    for pat in FORBIDDEN_GLOBS:
        if fnmatch.fnmatch(name, pat):
            return f"Matches forbidden sensitive-file pattern '{pat}'"

    return None


def collect_repo_files() -> list[str]:
    files: set[str] = set()
    for cmd in (
        ["git", "ls-files"],
        ["git", "diff", "--cached", "--name-only", "--diff-filter=ACMR"],
    ):
        proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
        if proc.returncode == 0:
            files.update(line.strip() for line in proc.stdout.splitlines() if line.strip())
    return sorted(files)


def main(argv: list[str]) -> int:
    candidates = argv if argv else collect_repo_files()
    violations: list[tuple[str, str]] = []

    for path in candidates:
        reason = is_sensitive(path)
        if reason:
            violations.append((path, reason))

    if violations:
        print("ERROR: Sensitive or stateful file(s) blocked from commit:", file=sys.stderr)
        for path, reason in violations:
            print(f"  - {path}: {reason}", file=sys.stderr)
        print(
            "Remove sensitive files from staging or use *.example templates instead.",
            file=sys.stderr,
        )
        return 1

    print(f"Sensitive-file check passed ({len(candidates)} file(s) checked).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
