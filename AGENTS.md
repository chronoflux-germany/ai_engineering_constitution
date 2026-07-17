# AI Engineering Constitution — DEF v4.1

This repository defines the **Deterministic Execution Framework (DEF)**: substantial changes run as a gated lifecycle with objective evidence at every step, and every run ends in an archived, reported outcome — never in an open loop.

```
SOURCE                 PLAN                    EXECUTION             DELIVERY
spec / issue /    →    PLAN.md            →    gated execution   →   delivery state → done
free-text intake       (checkpoints, gates,     (state machine,       (REPORT.md, git delivery,
+ clarifications       coverage, delivery       bounded retries,      archive, learnings)
                       declaration)             truth hierarchy)
```

## How to engage

- **Plan** ("deterministic planning", "erstelle plan"): follow `.cursor/rules/deterministic-planning.mdc` (Cursor) or `.claude/skills/deterministic-planning/SKILL.md` (Claude Code). Contract: `framework/plan-contract.md`. Template: `framework/planning-template.md`.
- **Execute** ("deterministic execution", "DEF", "nightshift", "führe plan aus"): follow `.cursor/rules/deterministic-execution.mdc` or `.claude/skills/deterministic-execution/SKILL.md`. Constitution: `framework/def-v4.md`. State file template: `framework/current_task-template.md`.

The full distilled constitution: [ESSENCE.md](ESSENCE.md) — the invariants below are its operational core.

## Core invariants (non-negotiable)

1. **Objective gates**: every step is validated by a non-human tool with a binary result — never "looks right".
2. **Truth hierarchy**: live query > configuration > documentation; assumption is forbidden as a sole basis. Functional health outranks process liveness — `active` is not healthy when logs or requests say otherwise.
3. **Bounded repetition**: max 3 retries per gate, max 3 plan versions per run — then a forced, recorded user decision (descope | accept partial | abandon).
4. **One state file**: `current_task.md` at the repo root is the sole canonical runtime state and always identifies the exact continuation point.
5. **Culmination (Axiom 9)**: `done` is reachable only through the delivery gate — report written, run archived into its `run_dir`, learnings appended. Success, partial, and abandoned all exit through the same gate.
6. **Persistence honesty**: unauthorized commits are never made; unpersisted progress is recorded as `PERSISTENCE_GAP`, undelivered outcomes as `DELIVERY_GAP` — gaps are standing obligations, not log lines.
7. **Safety overrides autonomy**: destructive or irreversible actions not named in PLAN.md, credential handling, and platform permission-gated actions always stop execution — even mid-nightshift.
