# PLAN.md

## Objective
<Exact target state in 1-3 sentences>

## Run Meta
run: <NNN-slug (spec-kit source) or YYYY-MM-DD-slug>
run_dir: <specs/NNN-slug/ or def/runs/<run>/, suffixed -2/-3 if the candidate already holds a closed run>
source: <specs/NNN-slug/spec.md | issue reference | free-text objective>
plan_version: 1/3
descoped_from: -

## Intake
- Q: <question asked> → A: <user's answer>
- Assumption: <explicit assumption; the feasibility proof treats it as an UNPROVEN candidate>

## Constraints
- <technical constraint>
- <operational constraint>
- <imported constitution rule, with citation (def/constitution.md or memory/constitution.md article)>

## Authoritative Sources
- Primary: <live API / runtime command / process output>
- Fallback: <config file>
- Documentation: <doc path if needed>

## Feasibility Proof
- [ ] Target technically reachable
- [ ] Required dependencies available
- [ ] Required sources reachable
- [ ] No contradiction in target state

## Coverage
<only when the source defines acceptance criteria; every criterion must be mapped or the plan is invalid>

| Criterion | Proven by |
|-----------|-----------|
| AC1: <criterion> | <CPn gate or Integration Gate> |

## Checkpoints

### CP1: <name>
**Entry**
<what must already be true, including functional readiness where relevant>

**Scope**
<one module, subsystem, or tightly-coupled change area>

**Source Of Truth**
- <highest available authority>

**Actions**
1. <concrete action>
2. <concrete action>

**Gate**
- `<validation command — read-only or idempotent; safe to run 4x unattended>`
- Expected result: <binary PASS criterion; for runtime work prefer health over mere process liveness>

**Retry Policy**
- max 3 retries

**Persistence**
- persistence commit after PASS (requires recorded commit authorization; branch: <working branch>)
- if unavailable: record `PERSISTENCE_GAP`

**Exit Condition**
- <when execution must stop and ask the user>

### CP2: <name>
**Entry**
<what must already be true, including functional readiness where relevant>

**Scope**
<scope>

**Source Of Truth**
- <authority>

**Actions**
1. <action>

**Gate**
- `<validation command — read-only or idempotent; safe to run 4x unattended>`
- Expected result: <binary PASS criterion; for runtime work prefer health over mere process liveness>

**Retry Policy**
- max 3 retries

**Persistence**
- persistence commit after PASS (requires recorded commit authorization; branch: <working branch>)
- if unavailable: record `PERSISTENCE_GAP`

**Exit Condition**
- <stop condition>

## Integration Gate
**Entry**
- All checkpoints passed; <what must be true to start the whole system>

**Gate**
1. `<command to start the relevant system or services; for deliverables with no startable runtime: invoke the deliverable via its strongest real consumption path instead>`
2. `<end-to-end command exercising one real path, e.g. curl against the real endpoint>`
- Expected result: <binary PASS criterion tied directly to the Objective / acceptance criteria>

**Retry Policy**
- max 3 retries

**Persistence**
- persistence commit after PASS (requires recorded commit authorization; branch: <working branch>)
- if unavailable: record `PERSISTENCE_GAP`

**On PASS**
- Enter the `delivery` state (DEF v4.1) — the run is complete only after the delivery gate passes.

## Delivery
mode: <pr | merge | tag | report-only>
target branch: <branch>
authorization: <recorded user yes/no for push/PR/merge; or 'none — delivery records DELIVERY_GAP'>

## Exit Conditions
- Architecture conflict
- Missing data
- Fatal tool error
- 3x gate failure
- Conflict between authoritative sources
- Plan budget exhausted (plan_version 3/3 and another re-plan needed) — forced terminal decision: descope | accept partial | abandon
- Safety override: destructive or irreversible actions not named in this plan, credential handling, platform permission-gated actions, or material scope expansion always stop execution.
