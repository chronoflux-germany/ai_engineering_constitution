# AI Engineering Constitution

Proven AI engineering focused on correctness, safety, verification, and operator control. Built from real-world experience, not benchmarks or demos.

This repository ships **DEF v4.1** — the Deterministic Execution Framework: a complete, gated lifecycle for AI-driven engineering work. It closes the gap most agent frameworks leave open at both ends: a verifiable intake before planning, and a mandatory culmination (**Mündung**) after execution — every run ends as an archived, reported outcome with learnings that feed the next run. No run ends in an open loop.

```
QUELLE                    PLAN                     STROM                    MÜNDUNG
spec.md (spec-kit) /  →   PLAN.md              →   gated execution      →   delivery state  →  done
issue / free text         + Run Meta (1/3)         feasibility_check            │
+ max 5 clarifications    + Coverage (AC→gate)     … integration_gate           ├─ REPORT.md (outcome, evidence, gaps)
+ constitution/learnings  + Delivery (mode+auth)        ↑    ↓                  ├─ learnings → def/constitution.md
                                                   bounded replan (max 3,       ├─ git: PR/merge/tag or DELIVERY_GAP
                                                   PLAN.v<k> receipts)          └─ archive → run_dir; root provably clean
                                                        ↓ at 3/3
                                                   DESCOPE|PARTIAL|ABANDON ─────┘  (all three exit through the same gate)
```

## Repository layout

| Path | Role |
|------|------|
| `framework/` | **Canonical, platform-neutral core** — the single source of truth |
| `framework/def-v4.md` | Execution constitution: nine axioms, state machine, truth hierarchy, delivery (Mündung), quality checks |
| `framework/plan-contract.md` | What a PLAN.md must contain to be safe to execute |
| `framework/planning-template.md` | PLAN.md skeleton |
| `framework/current_task-template.md` | Runtime state file skeleton |
| `.cursor/rules/` | **Cursor adapter** — two Agent-Requested rules (`.mdc`) that operate the framework |
| `.claude/skills/` | **Claude Code adapter** — the same two workflows as skills |
| `AGENTS.md` | Always-on entry point: lifecycle summary and the seven non-negotiable invariants |

The adapters are thin and behaviorally identical: the framework core (contract, constitution, templates) lives once in `framework/`; the adapters carry only the operating procedure and platform phrasing.

## Install into a project

**Cursor** — copy `.cursor/rules/`, `framework/`, and `AGENTS.md` into the project root. The rules attach automatically when a request matches their description (or attach manually via `@Cursor Rules`).

**Claude Code** — copy `.claude/skills/`, `framework/`, and `AGENTS.md` into the project root. Invoke via `/deterministic-planning` and `/deterministic-execution` (available from the next session).

**With [spec-kit](https://github.com/github/spec-kit)** — DEF composes upstream and downstream: `specs/NNN-slug/spec.md` is the highest-priority intake source, the run archives into the same feature directory, and `REPORT.md`'s constitution candidates feed `/speckit.constitution`. Exclusion rule: a feature directory containing `PLAN.md` is DEF-executed, one containing `tasks.md` is speckit-implemented — never both.

## The lifecycle in one paragraph

Planning fixes the objective source (spec > issue > free text), clears ambiguity with at most five recorded clarifications, and produces a `PLAN.md` whose haltelines each declare entry conditions, scope, source of truth, actions, a binary, safely re-runnable gate, a 3-retry budget, and persistence. Execution walks a closed state machine with `current_task.md` as the sole resumable state file: one checkpoint at a time, validated by tools, committed under recorded authorization, with next-checkpoint readiness re-proven from live sources before advancing. A failed run may re-plan at most twice (physical `PLAN.v<k>` receipts make the budget unfakeable); exhaustion forces a recorded three-way user decision. Every path — delivered, partial, abandoned — exits through the delivery state: consolidated evidence report, authorized git delivery (or an explicit `DELIVERY_GAP`), archival of all run artifacts into the run directory, and capped, evidence-cited learnings that the next plan reads as constraints.

## Provenance

DEF grew out of production use and was hardened through multiple rounds of adversarial multi-agent review: independent finder/verifier panels hunted contradictions (state-machine dead ends, crash-window gaps, authorization circularities, counter-laundering paths), and every confirmed finding was fixed and re-verified before release. Known, accepted limitations are documented as such in the framework files rather than hidden.

## License

See [LICENSE](LICENSE).
