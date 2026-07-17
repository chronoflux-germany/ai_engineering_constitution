---
name: deterministic-execution
description: Execute a PLAN.md deterministically with feasibility proof, checkpoint gates, bounded retries, source verification, a delivery state, and an end-to-end integration gate. Use when the user asks for it in English or German — e.g. "deterministic execution", "DEF", "AEE", "nightshift", "run the plan" / "Nachtschicht", "führe Plan aus" — or wants autonomous but verifiable step-by-step execution.
---

# Deterministic Execution

Use this skill to execute an existing `PLAN.md` with objective evidence instead of intuition.

## Quick Start

1. Read `framework/def-v4.md` (from the project root) before making changes.
2. Require a `PLAN.md` at the repository root. If none exists there, first check the newest run directory (`def/runs/*` or `specs/NNN-*`) for a half-closed delivery: an archived `current_task.md` whose `state:` is not `done`, or archived `PLAN.md` + `REPORT.md` while `current_task.md` is still at the root — in both cases complete the remaining delivery steps per def-v4's crash-recovery rule instead of planning anew. Otherwise stop and invoke the deterministic-planning skill via the Skill tool (or tell the user to run `/deterministic-planning`).
3. If `current_task.md` already exists, this is a resumed run: read it BEFORE any other action. Verify its `Objective` matches `PLAN.md`; if they differ, stop and ask the user. Then, BEFORE branching on the recorded state, run plan-version reconciliation: compare the `plan_version` mirror in `current_task.md` against root `PLAN.md` (on disagreement, the count of archived `PLAN.v*.md` receipts in the recorded `run_dir` is authoritative). If the root plan is newer, this is the first execution after a re-plan: the recorded `Current Checkpoint`, `blocked_from`, and `Last Validation Result` describe a superseded plan and are VOID — this is the single sanctioned exception to "never restart from `feasibility_check`" and to item 11's "never advance past `blocked_from`". Rewrite the state file against the new plan: update the mirror; keep all Quality Report tables and persistence records as historical evidence; clear `blocked_from` and `terminal_decision`; reset `ig_retry_count` to 0/3; re-run `feasibility_check` reusing the recorded commit and delivery authorizations; then find the continuation point by probing each new checkpoint's gate in order as non-counting status probes. A `max 0 retries` gate is never probed: it counts as passed only if its recorded Quality Report shows PASS for an unchanged gate definition (cite that evidence); otherwise it is the continuation point, and its Actions or gate may only be re-executed with the user's explicit go-ahead — never unattended. Set `Current Checkpoint` to the first un-passed checkpoint, `state: ready_for_checkpoint`, `retry_count: 0/3`. Otherwise branch on the recorded `state`:
   - If the user has requested abort or closure of this run: set `state: blocked` with `blocked_from: <recorded state>` and follow the terminal_decision path (items 11 and 13) instead of resuming.
   - `feasibility_check`: the run has not started executing — do not probe any checkpoint gate. Complete the feasibility proof and authorization resolution normally (both are idempotent), then proceed to `ready_for_checkpoint`.
   - `blocked`: do not run any reconcile gate — follow Required Workflow item 11 (the blocker needs user resolution first).
   - `delivery`: do not probe any checkpoint gate — re-check the delivery gate's idempotent file clauses and continue the delivery Actions where they stopped (see def-v4, Delivery).
   - Any other state: resume at the recorded `Current Checkpoint` — do NOT fall back to `feasibility_check` from a later state and do NOT re-execute checkpoints whose persistence commit exists. Because the recorded state may be stale, reconcile it with live evidence per the truth hierarchy: run the current checkpoint's declared gate once (a status probe that does not increment `retry_count`) — but NEVER probe a gate whose Retry Policy is `max 0 retries`; cite its recorded Quality Report evidence instead. If the proof passes and the checkpoint is the integration gate, enter `delivery`; if it passes for a normal checkpoint, treat it as `checkpoint_passed` and advance per the state machine; if it fails, resume at `editing` using `Next Exact Action`, keeping the recorded `retry_count`. Re-verify the current checkpoint's entry conditions from live sources before continuing.
4. Use `current_task.md` as the only canonical runtime state file. When creating it from `framework/current_task-template.md`, write the DEF entry under Canonical Sources as the real path to `framework/def-v4.md` as reachable from the project root, and verify the file exists at that path before proceeding.
5. If `.task_state.md` exists, read it once for migration context and continue writing only `current_task.md`.

## Required Workflow

1. Prove feasibility before the first edit.
2. Autonomy never overrides safety. Stop and ask the user before any destructive or irreversible action (deleting data or files, force-push, history rewrites, dropping or migrating production data, external side effects such as sending messages or publishing) and before any credential handling — even mid-nightshift. These stops are always permitted in addition to the plan's Exit Conditions. Routine per-checkpoint persistence commits are NOT such a stop: if commits are not authorized for this session, follow the Persistence Rule and record `PERSISTENCE_GAP` instead of pausing at every checkpoint.
3. Execute one checkpoint at a time.
4. Limit edits to the checkpoint scope.
5. Validate after every atomic edit or checkpoint gate.
6. Before running a declared gate whose command visibly mutates state (deploy, migration, data-writing request), check PLAN.md: if the side effect is declared there and the gate's Retry Policy is `max 0 retries`, run it exactly once — on failure go directly to `blocked` and ask the user before any re-run (never re-run unattended). If the mutation is NOT declared in PLAN.md, the gate violates the plan contract's Gate Design: treat the checkpoint as `blocked` and ask the user before the first run.
7. On failure, analyze and fix. Maximum 3 retries per gate.
8. Treat functional health as higher authority than mere process liveness. `active` is not enough when logs, health checks, or requests show a persistent fault.
9. If validation reveals a blocker that would prevent the next checkpoint or the integration gate, record it explicitly and stop before advancing.
10. If still failing after 3 retries, mark `blocked` in `current_task.md` and ask the user.
11. When resuming from `state: blocked`, or after the user resolves or waives a blocker: re-prove the blocked state's entry conditions from live sources, reset the retry counter to 0/3, and re-enter the state recorded in `blocked_from` — never advance past it. Single exception: the recorded `terminal_decision:` path of item 13, which enters `delivery`.
12. Integration gate PASS enters `delivery`, not `done`. The delivery state (see def-v4.1) writes REPORT.md into the run directory, appends learnings to `def/constitution.md`, performs the authorized git delivery (skipped with a `DELIVERY_GAP` note when the outcome is `abandoned`), and archives `PLAN.md` and `current_task.md` — `done` is reachable only through the delivery gate (Axiom 9). Never call the task complete before it passes.
13. Entering `delivery` without a passed integration gate is possible only from `blocked` (see def-v4 state machine — any state except `done` may enter `blocked` on user abort or hard blocker) and requires a `terminal_decision:` line in `current_task.md`, normalized to one of the tokens `accept_partial | abandon | descope-closure`, with the user's literal answer as evidence: `terminal_decision: accept_partial — "<user's words>"`.

Terminology: a "checkpoint" (CPn in PLAN.md) is the framework's execution unit — a stop line: execution halts at its gate and proceeds only on PASS. `checkpoint_passed` is entered when the gate passes, before any commit; the "persistence commit" is the git commit made after `checkpoint_passed`.

## Runtime States

Use exactly these states in `current_task.md`:

- `feasibility_check`
- `ready_for_checkpoint`
- `editing`
- `validating`
- `blocked`
- `checkpoint_passed`
- `integration_gate`
- `delivery`
- `done`

## Persistence Rule

- A persistence commit after each passed checkpoint is the default persistence, but committing requires explicit authorization: the user requested commits in this session, or `PLAN.md` records commit authorization (Constraints or Persistence).
- Resolve authorization once during `feasibility_check`: if not already on record, ask the user whether per-checkpoint persistence commits are approved and on which branch, and confirm the delivery mode and authorization declared in PLAN.md `## Delivery` in the same single question. Never commit on the default branch — create a working branch first unless the user explicitly approves it. Record the decisions (yes/no + branch; delivery mode + yes/no) in the `Persistence` and `Delivery` sections of `current_task.md`.
- Without recorded authorization, or with no repository: do not commit; record `PERSISTENCE_GAP` in `current_task.md` before claiming irreversible progress.
- An unresolved `PERSISTENCE_GAP` must be re-checked at every later checkpoint and disclosed in the final quality report before declaring `done`.

## Output Discipline

- Keep status updates short and evidence-based.
- After each checkpoint, update `current_task.md` and write the quality report into its `## Quality Report` section (one table per checkpoint, appended newest-last; echo the table in chat). Columns: `| # | Check | Result | Evidence |`, where Result is exactly PASS or FAIL (`NOT_RUN` exists only as the pre-run seed in a freshly created state file). Cover at minimum checks 1-6 from `framework/def-v4.md`.
- Keep every section of `current_task.md` current, including `Standing Constraints` and `Known Live Blockers`.
- The quality report must classify newly discovered blockers and state whether the next checkpoint is truly ready.
- Prefer runtime evidence over documentation or assumptions.

## Additional Resources

- Full execution constitution: `framework/def-v4.md`
- State file template: `framework/current_task-template.md`
