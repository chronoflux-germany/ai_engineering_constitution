# Operating Model — many agents, one standard

The Deterministic Execution Framework (DEF) governs one run. This document governs the space between runs: how several agents — and one human — hand work to each other without losing the proof.

It is a reference distilled from operation, not an installable component. Adapt names, labels and tools to your own stack. The failures behind the most important rules are in [CASEBOOK.md](CASEBOOK.md).

## Roles

| Role | Does | Never |
|------|------|-------|
| **Steering agent** | Keeps the flow: intake, slicing into one-problem tasks, routing, follow-up measurement | Builds itself |
| **Builder** | Builds exactly one sliced task, with a test path, up to a PR | Merges; widens scope |
| **Merge operator** | Reads the diff, checks that tests ran, triggers bot reviews, sets exactly one verdict label | Merges without human release |
| **Human** | Releases merges; decides content — major bumps, exposure, privacy, price, contract, law | Gets asked what a tool could prove |

## Handoff by label, not by call

- **Open a draft PR as soon as a branch exists.** The draft is the signal: CI runs from the start, bot findings arrive early, and the operator reads along.
- **Done is one move:** mark the PR ready for review *and* set `review:gate`. A draft carrying `review:gate` is a contradiction and blocks the merge.
- **The operator answers with exactly one label:** `merge-ready` (checked, green, awaiting human release), `blocked:agent` (something is missing — the reason is a PR comment), or `decision:human` (needs a content decision).
- **`merge-ready` is bound to the head commit.** Rebase, fix, new commit — the label falls and review starts over. Don't push after `merge-ready`.
- **Nobody merges their own PR** — not even "this one, it's trivial".
- **The open PRs are the queue.** No merge-queue issue, no status list, no progress document: every second copy goes stale, and then two agents argue about different realities.

## What the review checks

- **The diff, not the description.**
- **That tests ran,** not that they were reported green: `# skipped 0`. A suite with a skip counts as unchecked.
- **The ratchet** blocks deleted tests, removed test cases and skips mechanically. It cannot see a test that loses its assertions but keeps its `it(...)` line — only a reviewer sees that. Whoever loosens assertions writes down why.
- **The override** is a commit trailer (`Ratchet-Override: <reason>`). It is self-service and stays in the log forever: use it when it is right, and justify it so the reason still holds in six months.
- **Gate metrics** must be attributable to the diff, with a denominator large enough that noise cannot trip them. No valves. Business numbers are shown, never blocking.

## Change budget

Before editing: isolate the cause, name the violated invariant, choose the smallest sufficient intervention, fix the proof.

Default budget: one problem per PR, at most two production files, no new file, dependency or abstraction, nothing outside the causal path. More is allowed — justified before the edit, not after.

## Watchers instead of polling

Don't wait by asking repeatedly; it costs tokens and yields nothing. Run a watcher that stays silent while idle and wakes you only on a real event. Four properties are mandatory, each from a real failure:

1. **Check the token before use** — an empty token yields a 401 that looks like data.
2. **Check every call's exit code** — on a fault, stay silent instead of reporting noise.
3. **Exclude your own posts** — otherwise the watcher wakes itself.
4. **Run it attached, not detached** — otherwise it runs and reaches nobody.

And check regularly that your watcher is still alive. It ends at the first event and after a few hours, and a dead watcher does not report its own death. Never filter the event you are waiting for.

## Channels

- **Structural findings** — anything that outlives a single PR: architecture, recurring traps, cross-repository contracts — go into an issue, not a PR comment. A PR comment disappears with the merge.
- **Cross-repository orders** carry a prefix naming the receiving side.
- **Pull the inbox at the start of every work cycle,** before choosing the next task — and search across the organization, not just the current repository. Orders from elsewhere create no event in your watcher.
- **Every order that reached you gets an evidenced triage comment:** what you measured, what you adopt, what you reject and why. Leaving it silently is the only answer that doesn't count.

## Safety between agents

- **Permission-gated actions are never delegated** — closing someone else's issues, labels on foreign items, protected writes. One approval prompt blocks the receiving agent's entire session. Collect the decisions and present the writes to the human as one bundled gate.
- **An agent waiting for approval is a gate for the human,** not a reason for wake-up attempts.
- **Two budgets:** productive work, and machine work. Machine work only against a proven bottleneck, bounded in time, tokens and risk. A repair that repeatedly blocks its own build path has failed — don't re-slice it.

## Shared names

Agents do not invent IDs, abbreviations or type codes. Names come from one registry; new types enter as proposals and are never self-activated.
