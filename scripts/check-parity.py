#!/usr/bin/env python3
"""Content-parity gate for the DEF v4.1 adapters.

Invariant: the Cursor rules (.cursor/rules/*.mdc) and the Claude Code skills
(.claude/skills/*/SKILL.md) may differ TECHNICALLY (frontmatter format,
platform phrasing, @-references) but never in CONTENT. This script proves it:

1. Strips frontmatter from each adapter pair, applies the exact whitelist of
   allowed platform-phrasing substitutions, and requires a zero diff.
2. Requires framework/ to be platform-neutral (no Claude/Cursor/skill/harness
   wording, no platform paths).
3. Requires the shared trigger phrases to appear in both adapters' frontmatter.

Exit 0 = parity holds. Exit 1 = drift, with the offending diff printed.
Run from the repository root: python3 scripts/check-parity.py
"""
import difflib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# The complete whitelist of allowed differences (Claude wording -> Cursor wording).
SUBSTITUTIONS = {
    "deterministic-planning": [
        ("Use this skill to turn an objective",
         "Use this rule to turn an objective"),
        ("that the deterministic-execution skill can execute",
         "that the deterministic-execution rule can execute"),
        ("(the execution skill reconciles it against the new plan on next resume via its plan-version reconciliation rule)",
         "(the execution rule reconciles it against the new plan on next resume via its plan-version reconciliation rule)"),
        ("that run must be completed via `/deterministic-execution` first.",
         "that run must be completed via the deterministic-execution rule first."),
        ("A re-plan never edits `current_task.md` — the execution skill reconciles the in-flight state file on next resume.",
         "A re-plan never edits `current_task.md` — the execution rule reconciles the in-flight state file on next resume."),
        ("After the plan is complete, instruct the user to invoke the deterministic-execution skill by running `/deterministic-execution`.",
         "After the plan is complete, instruct the user to continue with the deterministic-execution rule (`.cursor/rules/deterministic-execution.mdc` — attach it via @Cursor Rules or ask for \"deterministic execution\")."),
    ],
    "deterministic-execution": [
        ("Use this skill to execute",
         "Use this rule to execute"),
        ("Otherwise stop and invoke the deterministic-planning skill via the Skill tool (or tell the user to run `/deterministic-planning`).",
         "Otherwise stop and apply the deterministic-planning rule (`.cursor/rules/deterministic-planning.mdc`)."),
    ],
}

TRIGGERS = {
    "deterministic-planning": ["deterministic planning", "erstelle Plan", "plane deterministisch", "plan framework", "DEF planning"],
    "deterministic-execution": ["deterministic execution", "DEF", "AEE", "nightshift", "run the plan", "Nachtschicht", "führe Plan aus"],
}

FRAMEWORK_FORBIDDEN = re.compile(r"harness|claude|cursor|skill tool|\.claude/|\.cursor/|\bskills?\b", re.I)

FRONTMATTER = re.compile(r"^---\n.*?\n---\n", re.S)
REFERENCED_FILES = re.compile(r"\n## Referenced Files\n.*\Z", re.S)


def fail(msg: str) -> None:
    print(f"PARITY FAIL: {msg}")
    sys.exit(1)


def frontmatter_of(text: str) -> str:
    m = FRONTMATTER.match(text)
    return m.group(0) if m else ""


def body_of(text: str) -> str:
    return FRONTMATTER.sub("", text, count=1)


def main() -> None:
    for name, subs in SUBSTITUTIONS.items():
        skill_path = ROOT / ".claude" / "skills" / name / "SKILL.md"
        rule_path = ROOT / ".cursor" / "rules" / f"{name}.mdc"
        skill_raw, rule_raw = skill_path.read_text(), rule_path.read_text()

        # 1. Body parity modulo the whitelist.
        skill_body = body_of(skill_raw)
        for old, new in subs:
            if old not in skill_body:
                fail(f"{skill_path}: expected phrase missing (whitelist stale): {old[:70]!r}")
            skill_body = skill_body.replace(old, new)
        rule_body = REFERENCED_FILES.sub("\n", body_of(rule_raw))
        if skill_body.strip() != rule_body.strip():
            diff = "\n".join(difflib.unified_diff(
                skill_body.strip().splitlines(), rule_body.strip().splitlines(),
                fromfile=str(skill_path), tofile=str(rule_path), lineterm=""))
            fail(f"content drift in pair '{name}':\n{diff}")

        # 2. Trigger parity in both frontmatters.
        for trigger in TRIGGERS[name]:
            for path, raw in ((skill_path, skill_raw), (rule_path, rule_raw)):
                if trigger not in frontmatter_of(raw):
                    fail(f"{path}: trigger phrase missing from frontmatter: {trigger!r}")

        # 3. Referenced Files section must exist in the .mdc and point at framework/.
        if "## Referenced Files" not in rule_raw or "@framework/" not in rule_raw:
            fail(f"{rule_path}: missing '## Referenced Files' section with @framework/ references")

    # 4. framework/ must be platform-neutral.
    for doc in sorted((ROOT / "framework").glob("*.md")):
        for i, line in enumerate(doc.read_text().splitlines(), 1):
            if FRAMEWORK_FORBIDDEN.search(line):
                fail(f"{doc}:{i}: platform-specific wording in canonical framework: {line.strip()[:90]!r}")

    print("PARITY OK: adapters are content-identical modulo the platform whitelist; framework/ is platform-neutral.")


if __name__ == "__main__":
    main()
