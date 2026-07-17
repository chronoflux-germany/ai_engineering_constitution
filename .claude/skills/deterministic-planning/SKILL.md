---
name: deterministic-planning
description: Create a DEF-compatible PLAN.md with intake (spec/issue/objective), feasibility proof, checkpoints, source-of-truth selection, objective gates, retry policy, persistence, coverage mapping, delivery declaration, and an end-to-end integration gate. Use when the user asks for it in English or German — e.g. "deterministic planning", "DEF planning", "plan framework" / "erstelle Plan", "plane deterministisch" — or needs an executable plan instead of ad-hoc steps.
---

# Deterministic Planning

Use this skill to turn an objective into a `PLAN.md` that the deterministic-execution skill can execute without reinterpretation.

## Quick Start

1. Read `framework/plan-contract.md` (from the project root).
2. Run the Intake step (below) to fix the objective source and clear ambiguity.
3. Clarify the target state, constraints, and authoritative sources.
4. Produce a `PLAN.md` at the repository root using `framework/planning-template.md`. Before writing, check for an existing `PLAN.md`: if its Objective matches the current objective, this is a re-plan — follow the Re-Plan Budget rules below; an in-flight `current_task.md` is EXPECTED on this branch and is retained unedited (the execution skill reconciles it against the new plan on next resume via its plan-version reconciliation rule). Otherwise (different Objective): show the user the old plan's Objective and ask whether to close that run first (a run is closed only through deterministic-execution's delivery state) or abort — never silently overwrite; if a `current_task.md` exists whose `state:` is anything other than `done`, warn the user that the old run is still in flight and must be resolved (finished through delivery, or closed via a recorded `terminal_decision:`) before a new PLAN.md is written. Also check the newest run directory for a half-closed delivery (archived `current_task.md` present but not marked `done`) — that run must be completed via `/deterministic-execution` first.
5. Ensure every checkpoint can be executed with objective evidence.

## Intake

Fix the objective source before writing any checkpoint. Source priority mirrors the truth hierarchy:

1. A spec file: `specs/NNN-slug/spec.md` (spec-kit) or a user-provided spec path — the authoritative WHAT.
2. An issue or ticket the user points at.
3. The user's free-text objective.

Rules:

- Record the chosen source in `## Run Meta` (`source:`). Derive the run id: reuse `NNN-slug` verbatim when the source is a spec-kit feature directory; otherwise `<YYYY-MM-DD>-<slug>`. Then resolve the run directory ONCE: `specs/NNN-slug/` (spec-kit) or `def/runs/<run>/`; if the candidate directory already contains a closed run's files (REPORT.md, or an archived `current_task.md` marked `done`), suffix `-2`, `-3`, … until it does not. Record both as `run:` and `run_dir:` in `## Run Meta` — every later receipt, archive, and gate rule uses the recorded `run_dir:`.
- If `def/constitution.md` exists, import its `## Rules` as planning constraints and read its `## Learnings` before decomposing checkpoints. If spec-kit's `memory/constitution.md` exists, its articles constrain gate design too (e.g. a TDD article forces test-command gates) — cite the constraining article in `## Constraints`.
- Consume clarifications already answered in the spec's `## Clarifications` section — do not re-ask them. For remaining ambiguity, write `[NEEDS CLARIFICATION: …]` markers, then ask the user at most 5 questions, one at a time; record each answer as a `- Q: … → A: …` line under `## Intake` in PLAN.md and delete the marker. Items the user cannot answer become explicit `Assumption:` lines, which the feasibility proof treats as UNPROVEN candidates.
- Intake gate — must pass before any checkpoint may be written: `## Run Meta` contains a `source:` line AND PLAN.md contains zero `NEEDS CLARIFICATION` markers.
- spec-kit exclusion rule: a feature directory containing `PLAN.md` is DEF-executed; one containing `tasks.md` is speckit-implemented — never both. If `tasks.md` already exists for the feature, stop and ask the user which track owns it.

## Coverage

When the source defines acceptance criteria (`AC<n>` in a spec, or checkable success conditions in an issue), `PLAN.md` must contain a `## Coverage` table mapping every criterion to the checkpoint gate or Integration Gate that proves it. An unmapped criterion makes the plan invalid — checkable: every AC id greppable in the source appears in the Coverage table. Derive the Integration Gate's PASS criterion from the acceptance criteria wherever possible.

## Planning Rules

- Plan for verifiability, not prose completeness.
- Define checkpoints instead of vague phases.
- Use one module or one tightly-coupled change area per checkpoint whenever possible.
- Every checkpoint must declare its source of truth and gate.
- Model readiness explicitly: `Entry` must define functional prerequisites, not just process presence.
- If a known live error would block a later checkpoint or the integration gate, add a prerequisite checkpoint for it instead of carrying it forward as a note.
- For runtime-facing work, gates must distinguish liveness from health.
- Include an explicit integration gate at the end.
- Declare the delivery mode and its authorization at plan time in `## Delivery` (mode: pr | merge | tag | report-only), so unattended execution never stalls on a delivery question.
- If feasibility cannot be proven, say so instead of fabricating a plan.

## Re-Plan Budget

- `## Run Meta` carries `plan_version: N/3` — one original plan plus at most two re-plans, mirroring the 3-retry gate budget one level up.
- Before rewriting PLAN.md for the same run AFTER execution has begun, archive the superseded plan into the recorded `run_dir` as `PLAN.v<N>.md` (pre-execution feasibility bounces rewrite the root PLAN.md in place — no receipt, no increment). A re-plan carries `run:` and `run_dir:` forward unchanged. Archiving is a MOVE, not a copy, and archive-then-write is one uninterruptible sequence: move the root PLAN.md, then immediately write the new plan with `plan_version: N+1/3`. Receipts are never overwritten: if the target `PLAN.v<N>.md` already exists, stop and surface the run-directory misconfiguration to the user. A re-plan never edits `current_task.md` — the execution skill reconciles the in-flight state file on next resume. The archived receipts are the budget's physical evidence: deterministic-execution's delivery gate verifies their count equals `plan_version − 1`. Recovery: if the repo root lacks PLAN.md but `PLAN.v*` receipts exist for the active run, a re-plan crashed mid-sequence — the new plan's version MUST be `count(PLAN.v*) + 1`, never a fresh `1/3`.
- Only re-plans after execution has begun consume budget; pre-execution feasibility bounces are clarification, not replanning.
- A fourth plan is a contract violation. At `3/3`, refuse to plan and present exactly three options, each of which terminates through the delivery state of deterministic-execution:
  - DESCOPE — a reduced objective becomes a NEW run, but only after the current run is closed through delivery with outcome `abandoned` and `descoped_from:` recorded in the new plan's Run Meta, so the budget cannot be laundered. Like ABANDON, this closing delivery performs no git delivery action.
  - ACCEPT PARTIAL — enter delivery with outcome `partial`.
  - ABANDON — enter delivery minimal: report, learnings, archive — no git delivery action.
  Record the user's decision normalized to `terminal_decision: <accept_partial | abandon | descope-closure> — "<user's literal words>"` in `current_task.md` (DESCOPE closes the current run as `descope-closure`). Only an explicit user-written increase of the budget line in `## Run Meta` reopens planning — a deliberate, recorded act, like a blocker waiver.

## Required Output

The resulting `PLAN.md` must include:

- objective and constraints
- run meta (run id, run_dir, source, plan_version, descoped_from) and intake record (clarifications, assumptions)
- feasibility proof checklist
- coverage table when the source defines acceptance criteria
- numbered checkpoints
- entry, scope, source of truth, actions, gate, retry policy, persistence, exit condition
- functional readiness criteria for runtime-sensitive checkpoints
- final integration gate
- delivery block (mode, target branch, authorization)

## Handoff

After the plan is complete, instruct the user to invoke the deterministic-execution skill by running `/deterministic-execution`.

## Additional Resources

- Plan contract: `framework/plan-contract.md`
- PLAN template: `framework/planning-template.md`
