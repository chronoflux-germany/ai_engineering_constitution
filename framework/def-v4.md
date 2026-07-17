---
title: DEF v4.1
---

# Deterministic Execution Framework (DEF) v4.1

DEF v4 keeps the v3 axioms but removes ambiguity by defining one canonical state file, one canonical execution protocol, and one truth hierarchy. v4.1 adds the culmination: a `delivery` state through which every run must end — `done` without a receipt no longer exists.

## Canonical Artifacts

- `PLAN.md`: static execution contract
- `current_task.md`: dynamic runtime memory and evidence log
- quality report: tabular proof after each completed checkpoint, stored in the `## Quality Report` section of `current_task.md`
- `REPORT.md`: the delivery receipt, written by the `delivery` state into the run directory
- run directory: resolved ONCE at intake and recorded as `run_dir:` in `## Run Meta` — `specs/NNN-slug/` when the plan's source is a spec-kit feature, else `def/runs/<run>/`; if the candidate directory already contains a closed run's files (REPORT.md, or an archived `current_task.md` marked `done`), intake suffixes `-2`, `-3`, … Every receipt, archive, and gate rule uses the recorded `run_dir:`.

Terminology: a "checkpoint" (CPn in PLAN.md) is the framework's execution unit — a stop line: execution halts at its gate and proceeds only on PASS. `checkpoint_passed` is entered when the gate passes, before any commit; the "persistence commit" is the git commit made after `checkpoint_passed`.

Legacy note:
- Read `.task_state.md` only for migration when present.
- Write only `current_task.md`.

## Nine Axioms

1. **Decomposability**: Break the goal into steps with objectively verifiable outcomes.
2. **Objective Gates**: Every step is validated by a non-human tool.
3. **Persistence**: Every passed checkpoint must be persisted. Preferred method: git commit.
4. **Bounded Repetition**: After a gate failure, analyze, fix, retry. Maximum 3 retries.
5. **Resumability**: `current_task.md` must always identify the exact point of continuation.
6. **Source Verification**: Use the highest available truth source.
7. **End-to-End Proof**: Partial gates do not replace full-system proof.
8. **Quality Checks**: Every completed checkpoint must end with a documented report.
9. **Culmination**: Every run terminates in an archived, reported outcome. `done` is reachable only through the delivery gate.

Resumption note (Axiom 5): on session start, an existing `current_task.md` is the entry point for resumption; reconcile its recorded state against live gate evidence before continuing — never restart from `feasibility_check` once the recorded state is past it (a recorded `feasibility_check` simply resumes the feasibility proof itself). If root `PLAN.md` carries a newer `plan_version` than the state file's mirror, apply the execution workflow's plan-version reconciliation rule (defined in the platform adapter) first: the recorded checkpoint describes a superseded plan and is void.

## Truth Hierarchy

Use the highest available source in this order:

1. Live query: API, runtime process, command output
2. Configuration: `.env`, YAML, TOML, JSON config
3. Documentation: README, comments, docs
4. Assumption: forbidden as sole basis

Rule:
- If a live source exists, it must be used.
- Lower layers are fallback, not primary evidence.
- When live sources disagree, functional health signals such as failed requests, health checks, or recurring critical log errors outrank mere process liveness.

## Feasibility Proof

Before the first edit, prove all of the following:

- the target is technically reachable
- required tools and dependencies are present
- the requested target state is logically consistent
- required sources are reachable and identified

If any proof item is missing, stop and ask the user. Do not edit first and clarify later.

## Checkpoint Contract

Every checkpoint in `PLAN.md` must declare:

- `Entry`
- `Scope`
- `Source Of Truth`
- `Actions`
- `Gate`
- `Retry Policy`
- `Persistence`
- `Exit Condition`

Prefer one module per checkpoint. Avoid multi-module edits unless the plan explicitly requires them.

## State Machine

The runtime state in `current_task.md` must be one of:

- `feasibility_check`
- `ready_for_checkpoint`
- `editing`
- `validating`
- `blocked`
- `checkpoint_passed`
- `integration_gate`
- `delivery`
- `done`

Allowed transitions:

- `feasibility_check` -> `ready_for_checkpoint`
- `feasibility_check` -> `blocked` when any feasibility proof item cannot be established; record the missing item as the blocker
- `ready_for_checkpoint` -> `editing`
- `editing` -> `validating`
- `validating` -> `editing` when gate fails and retry budget remains
- `validating` -> `blocked` when retry budget is exhausted or a hard blocker appears
- `validating` -> `checkpoint_passed` when the gate passes
- `checkpoint_passed` -> `ready_for_checkpoint` for the next checkpoint only after its entry conditions are re-proven from live sources
- `checkpoint_passed` -> `blocked` when a newly discovered blocker invalidates the next checkpoint readiness
- `checkpoint_passed` -> `integration_gate` for the final proof
- `integration_gate` -> `editing` when the end-to-end proof fails and `ig_retry_count` budget remains: increment `ig_retry_count`, fix within the failing checkpoint's scope (the detour gives that checkpoint a fresh `retry_count: 0/3`), then re-validate through the normal gate path back to `integration_gate` — `ig_retry_count` lives in `## Run Meta` and is never reset by Current Checkpoint rewrites
- `integration_gate` -> `blocked` when the end-to-end proof fails and `ig_retry_count` is exhausted, or a hard blocker appears
- `integration_gate` -> `delivery` when the end-to-end proof passes
- `delivery` -> `done` only when the delivery gate passes
- `delivery` -> `blocked` when the delivery gate fails after the retry budget or a hard blocker appears
- `blocked` -> the state it was entered from (recorded as `blocked_from` in `current_task.md`) only after the user resolves or waives the blocker, entry conditions are re-proven from live sources, and `retry_count` is reset to 0/3; record the user's resolution as evidence in `current_task.md`
- `blocked` -> `delivery` when a recorded `terminal_decision:` line (accept_partial | abandon | descope-closure) authorizes closing the run without a passed integration gate — this is the one exception to the return-to-origin rule
- any state except `done` -> `blocked` on an explicit user abort, a terminal-decision request, or a hard blocker that prevents the state's own work from completing; record `blocked_from` and the user's words or the blocker evidence. Exception: `delivery` may enter `blocked` only BEFORE the archive move — from the move onward, interruptions resolve through the crash-recovery rule, never through `blocked`

## Execution Loop

For every checkpoint:

1. Read the current checkpoint contract from `PLAN.md`.
2. Refresh live sources if the checkpoint depends on runtime truth.
3. Set `current_task.md` to `editing`.
4. Execute the checkpoint's `Actions` in order, one atomic change at a time. After each atomic change, run the cheapest applicable sanity check (syntax, build, lint) before the next change. A failed sanity check is fixed immediately within `editing` and does not consume the gate retry budget.
5. When all `Actions` of the checkpoint are complete, set `current_task.md` to `validating`.
6. Run the declared gate. The declared gate validates the whole checkpoint, not each individual atomic change; only declared-gate failures in `validating` count against the 3-retry budget.
7. If fail:
   - analyze cause
   - apply a targeted fix
   - increment retry counter
   - retry the gate
8. If 3 retries fail:
   - set state to `blocked`
   - record blocker and evidence
   - ask the user
9. If pass:
   - write the quality report
   - perform persistence (git commit, or record `PERSISTENCE_GAP` per the Persistence Policy)
   - mark the checkpoint passed
10. Before advancing to the next checkpoint:
   - refresh the next checkpoint entry conditions from live sources
   - record any blocker discovered during the previous gate
   - do not move forward if the next checkpoint is not functionally ready

Retry semantics: one retry = one analyze -> targeted fix -> gate re-run cycle. Every gate re-run after a failure increments `retry_count`, whether or not a fix was applied; re-running without an intervening fix is allowed only when the recorded analysis identifies a transient external cause, and it still consumes the budget. Integration-gate re-runs increment `ig_retry_count` in `## Run Meta` instead, never the Current Checkpoint's `retry_count`. Exception: the single reconciliation gate run performed when resuming a session (see Resumption note) is a status probe and does not increment either counter. `retry_count` is scoped to the current checkpoint: reset it to 0/3 when the `Current Checkpoint` block in `current_task.md` is rewritten for the next checkpoint.

## Re-Plan Budget (macro-loop bound)

The retry budget bounds a gate; `plan_version: N/3` in PLAN.md `## Run Meta` bounds the whole plan→execute→replan loop (mirrored in `current_task.md` `## Run Meta`; when the two mirrors disagree, the count of archived `PLAN.v*.md` files in the run directory is authoritative — files outrank counter claims). Rules:

- A re-plan carries `run:` and `run_dir:` forward unchanged; disagreeing `run_dir` mirrors between PLAN.md and current_task.md are a contract violation — stop and ask the user.
- A re-plan after execution has begun increments `plan_version` and requires archiving the superseded plan as `PLAN.v<N>.md` in the recorded `run_dir` first. Archiving is a MOVE, not a copy, and archive-then-write is one uninterruptible sequence: move the root `PLAN.md` to `PLAN.v<N>.md`, then immediately write the new plan with `plan_version: N+1/3`. Receipts are never overwritten: if the target `PLAN.v<N>.md` already exists, STOP and surface the run-directory misconfiguration to the user. A re-plan never edits `current_task.md` — the in-flight state file is reconciled by the execution workflow's plan-version reconciliation rule (defined in the platform adapter) on next resume. Recovery: a missing root `PLAN.md` beside existing receipts means a crash mid-re-plan — the new plan's version MUST be `count(PLAN.v*) + 1`, never a fresh `1/3`.
- At `3/3`, no fourth plan may be written. The user must choose exactly one terminal option, recorded as `terminal_decision: <accept_partial | abandon | descope-closure> — "<user's literal words>"` in `current_task.md`. All three terminate through the `delivery` state; DESCOPE records `descope-closure` and spawns its successor run only after the current run is archived with outcome `abandoned` and `descoped_from:` recorded in the successor's Run Meta.

## Persistence Policy

Preferred persistence (requires the commit authorization recorded during `feasibility_check`):

- `git add`
- `git commit`

Fallback when a persistence commit is unavailable:

- record `PERSISTENCE_GAP` in `current_task.md`
- explain why the checkpoint is not yet irreversible
- do not claim the same safety level as a committed checkpoint

An open `PERSISTENCE_GAP` is a standing obligation, not a log line:

1. keep one gap entry per affected checkpoint in `current_task.md` — never overwrite earlier gaps
2. at each subsequent checkpoint's persistence step, re-check whether a persistence commit has become available (repository exists and the user has authorized commits) — if yes, one commit covers all accumulated uncommitted work and closes every open gap
3. if commits are unavailable only because the user has not authorized them, ask the user once instead of silently accumulating gaps
4. entering `done` additionally requires REPORT.md to list every unresolved `PERSISTENCE_GAP` and state explicitly that the corresponding work is not checkpointed

## Integration Gate

A task is not complete until the system is validated as a whole.

Minimum expectations:

- the system starts, not just compiles
- one real execution path is exercised
- the observed behavior matches the requested outcome

If the deliverable has no startable runtime (pure library, configuration, schema, or documentation change), the plan must declare the strongest available real consumption path as the integration gate instead of a system start: import and invoke the library from a fresh script, load the config in the consuming tool, run the schema against real data, build and open the rendered docs. Omitting the integration gate is never allowed; only "system start" may be replaced, and only by real consumption — a bare build or compile does not qualify.

The integration gate is a gate like any other: bounded to 3 retries, with `blocked` and user escalation on exhaustion. Its counter is `ig_retry_count: 0/3` in `## Run Meta` — persistent across Current Checkpoint rewrites and crashes; user resolution of an integration-gate blocker resets it to 0/3.

On PASS the state machine enters `delivery` — the run is complete only after the delivery gate also passes.

## Delivery

Every run — delivered, partial, or abandoned — exits through this state. Entry: `integration_gate` PASS, or a recorded `terminal_decision:` from `blocked`. The delivery state is checkpoint-shaped: ordered Actions, a binary gate, max 3 retries, `blocked` on exhaustion, and its own quality table appended to `## Quality Report`.

Outcome classification at entry: `delivered` (integration gate passed), `partial` (accept_partial), or `abandoned` (abandon, or descope-closure). Cite the recorded integration-gate evidence from the Quality Report — never re-fire a gate whose Retry Policy is `max 0 retries`.

Actions, in order. The gate is evaluated in two halves around the archive move, and every clause is idempotent (file tests plus a read-only mode-proof command) — safe to re-check any number of times, so a session dying mid-delivery always resumes cleanly:

1. **REPORT.md** in the run directory: outcome; objective vs. delivered (one row per Coverage criterion: MET / UNMET / DESCOPED, with gate evidence); one summary row per checkpoint from the Quality Report tables; `git log --oneline <base>..HEAD` commit list; every unresolved `PERSISTENCE_GAP` and `DELIVERY_GAP`; replan history (`plan_version` plus one line per archived `PLAN.v<k>.md` with its reason); a `## Constitution candidates` subsection listing principle-grade learnings for the USER to apply (to `def/constitution.md` `## Rules`, or via `/speckit.constitution`) — never auto-applied.
2. **Learnings**: append at most 3 one-line entries to `## Learnings` in `def/constitution.md` (create the file lazily), format `- [<run>] CP<n>: <what failed> → <rule that would have prevented it>`. Floor gate: entry count ≥ the number of `blocked` episodes plus gates with `retry_count` > 0 recorded in `current_task.md`, where a nonzero `ig_retry_count` counts as one such gate (capped at 3 — merge related failures into one rule). Consolidate duplicates when the section exceeds ~100 lines.
3. **Git delivery**, keyed on outcome FIRST: outcome `abandoned` (from abandon or descope-closure) → perform NO mode action regardless of declared mode and authorization; record `DELIVERY_GAP: none required — run abandoned; mode <mode> intentionally not performed` in REPORT.md (this line satisfies gate clause 3). Outcomes `delivered` and `partial` → perform the action per PLAN.md `## Delivery` mode under its recorded authorization (`partial` must be clearly marked PARTIAL in the PR title, tag message, or report): `pr` → push the working branch and `gh pr create` with the REPORT summary as body (never merge autonomously — merging is the user's act); `merge` → only with explicit recorded authorization, never into the default branch without it; `tag` → annotated tag `def/<run>`; `report-only`, or missing/denied authorization → record `DELIVERY_GAP: <the exact commands the user must run>` in REPORT.md. `DELIVERY_GAP` follows the same standing-obligation rules as `PERSISTENCE_GAP`.
4. **Pre-move verification** (first half of the gate, while `current_task.md` is still at root): REPORT.md is complete (one row per Coverage criterion and per checkpoint); the mode-specific proof holds or a `DELIVERY_GAP` line is present; `count(PLAN.v*.md) == plan_version − 1`. A failure here retries within `delivery` under the normal 3-retry budget; exhaustion → `blocked` (the state file is still at root, so the normal blocked machinery applies).
5. **Archive move** — the only non-idempotent act, in mandatory order: move `PLAN.md` first, then `current_task.md` — so a crash between the two moves always leaves the state file at root where the resume machinery finds it. The repo root is now clean — the next run cannot collide.
6. **Completion** (second half of the gate, and the `delivery` -> `done` transition itself): in the ARCHIVED `current_task.md`, set `state: done`, record the outcome, and append the delivery quality table; commit the archive as the final persistence commit (or record `PERSISTENCE_GAP` in REPORT.md). `state: done` may exist only in the archived file — a root `current_task.md` never reaches `done`.

Delivery gate (all clauses binary and idempotent; clauses 3-4 are checked pre-move in step 4, clauses 1-2 hold post-move):

1. the run directory contains `REPORT.md`, `PLAN.md`, and `current_task.md`
2. the repo root contains neither `PLAN.md` nor `current_task.md`
3. the mode-specific proof holds: `gh pr view --json url` returns a URL, or the tag is listed, or the merge commit is reachable from the target branch, or a `DELIVERY_GAP` line is present in REPORT.md
4. plan-version receipts are consistent (`count(PLAN.v*.md) == plan_version − 1`)

Only when all clauses hold and step 6 has recorded it: the run is `done`.

Crash recovery: if the repo root has neither `PLAN.md` nor `current_task.md` but the newest run directory contains both plus REPORT.md, and the archived `current_task.md` is not yet marked `done`, this is a half-closed delivery — perform step 6 and re-verify the full gate. If the run directory holds `PLAN.md` and REPORT.md while `current_task.md` is still at the root with `state: delivery`, the crash happened between the two moves — finish moving `current_task.md`, then perform step 6. Never treat a half-closed run as a fresh repository.

## Quality Checks

After every completed checkpoint, document a table with PASS or FAIL evidence.

Report format, written to the `## Quality Report` section of `current_task.md`: `| # | Check | Result | Evidence |`, one table per checkpoint, appended newest-last, echoed in chat. Result is exactly PASS or FAIL — `NOT_RUN` is permitted only in a freshly seeded state file before the check first executes; it is never a valid result for a completed checkpoint. Field enums elsewhere in `current_task.md`: `Next Checkpoint Readiness` status is READY or NOT_READY; `Last Validation Result` status is PASS, FAIL, or NOT_RUN; `Persistence` status is pending, committed, or PERSISTENCE_GAP; `Delivery` status is pending, delivered, or DELIVERY_GAP. The tables below specify which checks to run and what evidence satisfies them.

Minimum checks:

| # | Check | Evidence expectation |
|---|-------|----------------------|
| 1 | Declared gate | Exit 0 or expected result |
| 2 | Build or syntax | No build or syntax errors |
| 3 | Source verification | Live or authoritative source cited |
| 4 | Documentation state | `current_task.md` updated |
| 5 | Next checkpoint readiness | Live evidence says ready or blocker recorded |
| 6 | Persistence | Commit hash recorded, or open `PERSISTENCE_GAP` listed |

Extended checks for deployments or end-to-end proof:

| # | Check | Evidence expectation |
|---|-------|----------------------|
| 7 | Smoke test | Real request succeeds |
| 8 | Service status | Running and stable |
| 9 | Remote reachability | Expected HTTP response |
| 10 | Client behavior | Client process or flow works |

The `delivery` state appends its own final table covering the delivery gate clauses (report present, root clean, mode proof or `DELIVERY_GAP`, receipts consistent).

## Exit Conditions

The agent must stop and ask the user when any of these applies:

- architecture conflict
- missing data that cannot be derived locally
- fatal tool error requiring redesign
- 3 failed retries at the same gate
- contradiction between authoritative sources
- a failed feasibility proof item (see Feasibility Proof)
- an Exit Condition declared for the current checkpoint in PLAN.md
- plan budget exhausted (`plan_version: 3/3` and another re-plan needed) — present the terminal decision: descope | accept partial | abandon

Outside these conditions and the safety override below, do not interrupt the run — continue autonomously; this list exists to bound unnecessary interruptions.

Safety override: this list never authorizes bypassing safety. Regardless of the list, stop and ask before any destructive or irreversible action not explicitly named in PLAN.md, before entering or handling credentials or secrets, before any action the agent platform gates behind explicit user permission (sending messages, publishing, purchases, submitting forms), and when required work materially exceeds the planned scope.

## Anti-Patterns

Never do the following:

- guess instead of validate
- make mass edits without intermediate validation
- continue after a failed gate without analysis
- trust static documentation over a reachable live source
- accept "build passes" as proof that the system works
- treat `active` as equivalent to healthy when stronger live evidence contradicts it
- carry a discovered blocking runtime error forward as a side note and continue anyway
- end the session without recording the exact continuation point
- declare a run finished without its delivery gate — `done` without an archived report, receipt, and learnings is the endless loop DEF exists to end
