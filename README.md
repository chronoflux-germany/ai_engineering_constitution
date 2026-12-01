![AI Engineering Constitution v5 — from one disciplined agent to a team of agents: governance, determinism, verification, operator control](assets/banner.png)

# AI Engineering Constitution

Proven AI engineering focused on correctness, safety, verification, and operator control. Built from real-world experience, not benchmarks or demos.

> **Instructions don't replace tools.** An agent can read a rule and still break it; a gate can't be talked out of its verdict. Every rule here is meant to end up where every run passes — a template, a checker, a CI gate. And every gate needs proof that it bites: a known fault it catches. → [What enforces it here](OPERATING.md#what-enforces-it-here)

*Deutsche Kurzfassung: [README.de.md](README.de.md)*

**v5 — from one disciplined agent to a team of agents that holds the same standard.**

Version 4.1 answered one question: how does a single AI agent take one change from intake to a provable, delivered end? Since then we have run many agents side by side — planning, building, reviewing, merging — every day for months. The execution core is unchanged. What we learned sits around it: an operating model for handing work between agents without losing the proof, and a casebook of the real failures every rule came from.

| Layer | Where | Answers |
|-------|-------|---------|
| **Essence** | [ESSENCE.md](ESSENCE.md) | The spirit in 37 sentences — 25 for the single run, 12 learned in operation |
| **Execution core — Deterministic Execution Framework (DEF), unchanged since v4.1** | [framework/](framework/) + adapters | How one agent runs one change to a provable, delivered end |
| **Operating model** | [OPERATING.md](OPERATING.md) | How many agents hand work to each other — and to a human — without losing proof |
| **Casebook** | [CASEBOOK.md](CASEBOOK.md) | The failures behind the rules, anonymized |

Rules without their failures read like opinions. The casebook is why these aren't.

## The execution core

This repository ships **DEF v5** — the Deterministic Execution Framework. Its execution core is unchanged since v4.1: operational discipline for AI-driven engineering, as a complete, gated lifecycle. It closes the gap most agent frameworks leave open at both ends: a verifiable intake before planning, and a mandatory culmination — the delivery stage — after execution — every run ends as an archived, reported outcome with learnings that feed the next run. No run ends in an open loop.

```
SOURCE                    PLAN                     EXECUTION                DELIVERY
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
| `ESSENCE.md` | The constitution distilled to 37 sentences |
| `OPERATING.md` | Operating model for many agents: roles, label handoff, review, watchers, channels |
| `CASEBOOK.md` | The real failures behind the rules, anonymized |
| `framework/` | **Canonical, platform-neutral core** — the single source of truth |
| `framework/def-v4.md` | Execution constitution: nine axioms, state machine, truth hierarchy, delivery, quality checks |
| `framework/plan-contract.md` | What a PLAN.md must contain to be safe to execute |
| `framework/planning-template.md` | PLAN.md skeleton |
| `framework/current_task-template.md` | Runtime state file skeleton |
| `.cursor/rules/` | **Cursor adapter** — two Agent-Requested rules (`.mdc`) that operate the framework |
| `.claude/skills/` | **Claude Code adapter** — the same two workflows as skills |
| `AGENTS.md` | Always-on entry point: lifecycle summary and the seven non-negotiable invariants |
| `CLAUDE.md` | One-line import of `AGENTS.md`, so Claude Code auto-loads the same always-on constitution Cursor does |
| `scripts/check-parity.py` | Content-parity gate (see below) |
| `examples/publish-gate/` | Example of an enforcing tool: publish gate with positive control, leak scan and read-back, plus the test that proves it bites |
| `.github/workflows/gates.yml` | Runs the parity gate and the publish-gate test on every push |

## Content parity — a gate, not a promise

Both platforms get **identical content**; only the format differs. This is an enforced invariant, DEF-style:

```
python3 scripts/check-parity.py
```

The gate strips frontmatter from each adapter pair, applies the exact whitelist of allowed platform phrasings (e.g. "skill"/"Skill tool" ↔ "rule"/`@Cursor Rules`), and requires a zero diff — plus platform-neutral `framework/` docs, identical trigger phrases in both frontmatters, and intact `@framework/` references. Any one-sided edit fails the gate. It runs in CI on every push (`.github/workflows/gates.yml`).

The framework core (contract, constitution, templates) lives once in `framework/`; the adapters carry only the operating procedure and platform phrasing.

## Install into a project

**Cursor** — copy `.cursor/rules/`, `framework/`, and `AGENTS.md` into the project root. The rules attach automatically when a request matches their description (or attach manually via `@Cursor Rules`); Cursor reads `AGENTS.md` natively.

**Claude Code** — copy `.claude/skills/`, `framework/`, `AGENTS.md`, and `CLAUDE.md` into the project root. `CLAUDE.md` imports `AGENTS.md`, so the always-on constitution is identical to Cursor's. Invoke via `/deterministic-planning` and `/deterministic-execution` (available from the next session).

**With [spec-kit](https://github.com/github/spec-kit)** — DEF composes upstream and downstream: `specs/NNN-slug/spec.md` is the highest-priority intake source, the run archives into the same feature directory, and `REPORT.md`'s constitution candidates feed `/speckit.constitution`. Exclusion rule: a feature directory containing `PLAN.md` is DEF-executed, one containing `tasks.md` is speckit-implemented — never both.

**Running several agents** — `OPERATING.md` is a reference, not an installable: adapt its roles and labels to your own CI, review bots and approval flow.

## The lifecycle in one paragraph

Planning fixes the objective source (spec > issue > free text), clears ambiguity with at most five recorded clarifications, and produces a `PLAN.md` whose checkpoints each declare entry conditions, scope, source of truth, actions, a binary, safely re-runnable gate, a 3-retry budget, and persistence. Execution walks a closed state machine with `current_task.md` as the sole resumable state file: one checkpoint at a time, validated by tools, committed under recorded authorization, with next-checkpoint readiness re-proven from live sources before advancing. A failed run may re-plan at most twice (physical `PLAN.v<k>` receipts make the budget unfakeable); exhaustion forces a recorded three-way user decision. Every path — delivered, partial, abandoned — exits through the delivery state: consolidated evidence report, authorized git delivery (or an explicit `DELIVERY_GAP`), archival of all run artifacts into the run directory, and capped, evidence-cited learnings that the next plan reads as constraints.

## Provenance

Built and battle-tested at [maerkische.works](https://maerkische.works) — where controlled execution is the product promise, this is the engineering constitution behind it. DEF grew out of production use and was hardened through multiple rounds of adversarial multi-agent review: independent finder/verifier panels hunted contradictions (state-machine dead ends, crash-window gaps, authorization circularities, counter-laundering paths), and every confirmed finding was fixed and re-verified before release. Known, accepted limitations are documented as such in the framework files rather than hidden.

Version 5 adds what months of running a team of agents taught us. The rules in `OPERATING.md` and in Part II of `ESSENCE.md` come from that operation; `CASEBOOK.md` documents the failures behind the most important of them.

## License

See [LICENSE](LICENSE).

---

Maintained by Tommy Sauermann — AI Systems & Infrastructure, [maerkische.works](https://maerkische.works)
