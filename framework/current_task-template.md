# current_task.md

## Objective
<One-sentence target state>

## Standing Constraints
- Safety override: destructive/irreversible actions and credential handling always require user confirmation, regardless of Exit Conditions.

## Canonical Sources
- DEF: <path to framework/def-v4.md as it resolves from the project root, e.g. framework/def-v4.md>
- PLAN: `PLAN.md`
- Runtime evidence:
  - <command or API call>
  - <command or API call>

## Feasibility Proof
- [ ] Target technically reachable
- [ ] Dependencies verified
- [ ] Required sources reachable
- [ ] Target state has no logical contradiction
- [ ] Commit authorization resolved (yes/no + branch)

## Run Meta
run: <NNN-slug or YYYY-MM-DD-slug, from PLAN.md ## Run Meta>
run_dir: <mirror of PLAN.md ## Run Meta>
plan_version: <mirror of PLAN.md; on disagreement, the count of archived PLAN.v*.md files in the run_dir is authoritative>
ig_retry_count: 0/3
terminal_decision: -

## Current State
state: feasibility_check
blocked_from: <state the block came from, or empty>

## Current Checkpoint
id: CP1
entry: <what must already be true>
scope: <module or files>
gate: <objective validation command>
retry_count: 0/3

## Last Validation Result
status: NOT_RUN
evidence: <latest tool output or result>
reason: <empty until needed>

## Known Live Blockers
- <none or blocker + evidence>

## Next Checkpoint Readiness
status: NOT_READY
evidence: <live proof that the next checkpoint entry is satisfied, or the blocker that prevents it>

## Quality Report
| # | Check | Result | Evidence |
|---|-------|--------|----------|
| 1 | Declared gate | NOT_RUN | not run yet |
| 2 | Build or syntax | NOT_RUN | not run yet |
| 3 | Source verification | NOT_RUN | not run yet |
| 4 | Documentation state | NOT_RUN | not run yet |
| 5 | Next checkpoint readiness | NOT_RUN | not run yet |
| 6 | Persistence | NOT_RUN | not run yet |

## Persistence
status: pending
authorization: <yes|no>
branch: <working branch>
notes: <persistence commit hash, or one `PERSISTENCE_GAP: CP<n> - <reason>` line per affected checkpoint>

## Delivery
status: pending
mode: <pr | merge | tag | report-only, from PLAN.md ## Delivery>
authorization: <yes|no>
outcome: -
proof: <PR URL | tag | merge commit | DELIVERY_GAP reason>

## Next Exact Action
<single next step>
