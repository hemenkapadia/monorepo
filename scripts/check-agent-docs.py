#!/usr/bin/env python3
"""Validate .agents/skills/*/SKILL.md frontmatter and relative Markdown links.

Runs cleanly with stdlib Python 3 (uses PyYAML when installed for strict parsing).
"""

from __future__ import annotations

import pathlib
import re
import sys

SKILL_NAME_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
LINK_RE = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
FRONTMATTER_RE = re.compile(r"^---\n(.*?)\n---\n", re.DOTALL)

DOC_GLOBS = (
    "AGENTS.md",
    "infra/AGENTS.md",
    "CLAUDE.md",
    "README.md",
    ".github/*.md",
    ".agents/**/*.md",
    "docs/**/*.md",
)


def parse_frontmatter(raw: str) -> dict[str, str]:
    try:
        import yaml  # type: ignore

        data = yaml.safe_load(raw)
        if not isinstance(data, dict):
            return {}
        return {str(k): str(v).strip() for k, v in data.items() if v is not None}
    except ImportError:
        result: dict[str, str] = {}
        current_key: str | None = None
        for line in raw.splitlines():
            if not line.strip() or line.lstrip().startswith("#"):
                continue
            if not line.startswith((" ", "\t")) and ":" in line:
                key, val = line.split(":", 1)
                current_key = key.strip()
                cleaned = val.strip().lstrip(">-").strip().strip("'\"")
                result[current_key] = cleaned
            elif current_key:
                result[current_key] = (result[current_key] + " " + line.strip()).strip()
        return result


def validate_skills(root: pathlib.Path) -> list[str]:
    errors: list[str] = []
    skills_dir = root / ".agents" / "skills"
    if not skills_dir.exists():
        return errors

    skill_files = sorted(skills_dir.glob("*/SKILL.md"))
    for skill_file in skill_files:
        text = skill_file.read_text(encoding="utf-8")
        match = FRONTMATTER_RE.match(text)
        if not match:
            errors.append(f"{skill_file}: missing YAML frontmatter block")
            continue

        fm = parse_frontmatter(match.group(1))
        name = fm.get("name", "")
        desc = fm.get("description", "")
        dir_name = skill_file.parent.name

        if not name:
            errors.append(f"{skill_file}: missing required frontmatter field 'name'")
        elif not SKILL_NAME_RE.match(name):
            errors.append(
                f"{skill_file}: skill name '{name}' must be lowercase hyphenated (verb-noun kebab-case)"
            )
        elif name != dir_name:
            errors.append(f"{skill_file}: frontmatter name '{name}' does not match directory '{dir_name}'")

        if not desc:
            errors.append(f"{skill_file}: missing required frontmatter field 'description'")

    return errors


def validate_markdown_links(root: pathlib.Path) -> tuple[int, int, list[str]]:
    errors: list[str] = []
    md_files: set[pathlib.Path] = set()
    for pattern in DOC_GLOBS:
        md_files.update(root.glob(pattern))

    checked_links = 0
    for md_file in sorted(md_files):
        text = md_file.read_text(encoding="utf-8")
        for target in LINK_RE.findall(text):
            if target.startswith(("http://", "https://", "mailto:", "#")):
                continue
            clean = target.split("#", 1)[0].strip()
            if not clean:
                continue
            checked_links += 1
            resolved = (md_file.parent / clean).resolve()
            if not resolved.exists():
                rel = md_file.relative_to(root)
                errors.append(f"{rel}: broken relative link '{target}'")

    return len(md_files), checked_links, errors


def main() -> int:
    root = pathlib.Path.cwd()
    errors: list[str] = []

    errors.extend(validate_skills(root))
    file_count, link_count, link_errors = validate_markdown_links(root)
    errors.extend(link_errors)

    if errors:
        print("ERROR: Agent documentation / skill integrity check failed:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    skill_count = len(list((root / ".agents" / "skills").glob("*/SKILL.md")))
    print(
        f"Agent docs check passed ({skill_count} skills validated, "
        f"{link_count} relative links across {file_count} Markdown files)."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
