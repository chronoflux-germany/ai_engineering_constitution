# DEF Planning Contract

This document defines the minimum structure for plans that are safe to execute with the deterministic-execution workflow.

## Planning Goal

Produce a `PLAN.md` that removes ambiguity from execution. The plan must answer:

- what is the exact target state
- how feasibility is proven before editing
- which checkpoints exist
- what each checkpoint may touch
- how each checkpoint is objectively validated
- when execution must stop and ask the user

## Required Sections

Every `PLAN.md` must contain:

1. `Objective`
2. `Run Meta` (run id, run_dir, source, plan_version, descoped_from)
3. `Intake` (clarification Q/A record, explicit assumptions)
4. `Constraints`
5. `Authoritative Sources`
6. `Feasibility Proof`
7. `Coverage` (required when the source defines acceptance criteria)
8. `Checkpoints`
9. `Integration Gate`
10. `Delivery` (mode, target branch, authorization)
11. `Exit Conditions`

## Checkpoint Schema

Each checkpoint must include these fields:

- `Entry`
- `Scope`
- `Source Of Truth`
- `Actions`
- `Gate`
- `Retry Policy`
- `Persistence`
- `Exit Condition`

`Entry` is a readiness contract, not a loose starting note.

For runtime-sensitive work, `Entry` must distinguish:

- process liveness
- functional health
- known blockers that must be cleared first

If logs, health checks, or API responses contradict a simple `active` service state, the checkpoint is not ready.

## Authoritative Sources

Prefer sources in this order:

1. live query or runtime evidence
2. configuration
3. documentation
4. assumption

If a live source is available, the plan should reference it first.

## Feasibility Proof Requirements

The plan must define how to prove:

- target reachability
- dependency presence
- source availability
- absence of goal contradictions

If any item cannot be proven up front, the plan must say `UNPROVEN` and stop short of promising deterministic execution.

## Gate Design

Every gate must be executable and produce a binary result.

Every gate must also be safe to re-run unattended: the retry policy executes a gate up to 4 times (initial run + 3 retries), so a gate command must be read-only or idempotent and must never deploy, mutate or migrate data, delete anything, or prompt for credentials. Commands with side effects belong in `Actions`, never in `Gate`. If a gate must exercise a path with unavoidable side effects (e.g. the Integration Gate's real end-to-end run), the plan must state the side effect explicitly and set that gate's `Retry Policy` to `max 0 retries — ask the user before any re-run`.

For runtime-facing changes, a gate should prefer functional health evidence over process liveness alone. A service that is `active` but continuously failing authentication, health checks, or critical requests does not satisfy readiness.

Good examples:

- `npm test -- app/auth`
- `cargo check -p api`
- `curl http://localhost:3000/health`
- `python scripts/verify_step.py`

Weak examples:

- "inspect manually"
- "looks right"
- "should work now"

## Run Meta and Re-Plan Budget

`plan_version: N/3` bounds the plan→execute→replan macro-loop: one original plan plus at most two re-plans. A `PLAN.md` with `plan_version` greater than `3/3` is an invalid plan. Every re-plan must first archive the superseded plan into the run directory as `PLAN.v<N>.md` (a move, not a copy; the archive move and the new plan's write form one uninterruptible sequence). The archived receipts are physical evidence: their count must equal `plan_version − 1` at every rest state, and the delivery gate re-verifies this. At exhaustion, planning refuses and forces the terminal decision (descope | accept partial | abandon), each of which terminates through the delivery state.

## Coverage

When the objective source defines acceptance criteria, every criterion must be mapped in the `## Coverage` table to the checkpoint gate or Integration Gate that proves it. An unmapped criterion makes the plan invalid. This closes the gap between "intake recorded the criteria" and "a gate actually proves each one".

## Delivery Declaration

The `## Delivery` section fixes, at plan time, how the run culminates: mode (`pr | merge | tag | report-only`), target branch, and the recorded user authorization for push/PR/merge. Without recorded authorization, the delivery state must record `DELIVERY_GAP` instead of performing the action. The delivery gate itself must follow the Gate Design rules: idempotent file-existence tests plus a mode-specific proof command (`gh pr view --json url`, tag listed, merge commit reachable, or a `DELIVERY_GAP` line present), safe to re-run unattended.

## Readiness Propagation

Plans must prevent false progress between checkpoints.

- A passed checkpoint does not automatically mean the next checkpoint is ready.
- If a validation step reveals a blocker that would invalidate the next checkpoint or the final integration gate, the plan must either:
  - add a prerequisite checkpoint for that blocker, or
  - declare execution blocked until the blocker is resolved.

## Integration Gate

The final gate must validate the system as a whole:

- start the relevant system, or, when no startable runtime exists, invoke the deliverable through its strongest real consumption path (real import-and-call script, config loaded by the consuming tool, schema run against real data)
- execute a real path
- compare behavior to the requested target

The integration gate is a gate: it must satisfy the Gate Design rules above — an executable command with a binary expected result.

Without this section, the plan is incomplete.
