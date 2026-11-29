# Casebook

The rules in this constitution were paid for. This is part of the bill.

Each case is a real failure from running AI agents in production engineering. Names, hosts and repositories are removed; mechanisms, numbers and consequences are kept. Every case follows the same shape: what happened, and the rule that came out of it. The rules themselves live in [ESSENCE.md](ESSENCE.md) and [OPERATING.md](OPERATING.md).

> "I treat tool output as unverified — but my own conclusions as facts. That is the actual asymmetry."
> — an agent's self-analysis, and the starting point for half of this file

---

## A. Proof

### A1 — 41 green tests, 404 on the first real call

**What happened.** A delivery passed acceptance with 41 of 41 tests green. The first real run failed with 404: the code called `/api/v1/…`, the app only served `/api/…`. The tests used mocks built with the same wrong path.

**The rule.** A mock proves nothing about the path it replaces. Before acceptance, check every call against the real thing once — the route table, or one real request.

### A2 — The self-test that locked the bug in

**What happened.** A tool read a stale copy of the main branch before refreshing it. Its self-test contained a counter-probe — which expected exactly that stale reading. The bug stayed green for a month and discarded long agent runs along the way.

**The rule.** A counter-probe must build a state the tool cannot repair by itself. Otherwise it pins the current behaviour, not the intent.

### A3 — The test that waited for nothing

**What happened.** A race-condition test polled the database until a lock appeared. The query returned the column under a different name, so the loop read `undefined` and ran its full five seconds every time. The test was green. It never tested the race.

**The rule.** A case that lasts exactly one loop length never met its condition. Assert that the wait condition was reached — and look at durations, not just verdicts.

### A4 — Mutations that never landed

**What happened.** A delivery advertised "mutation guards". They changed thresholds, not source code. Four of eight production paths were wrong — all in places the fixtures bypassed.

**The rule.** A test counts only if it actually ran (zero skipped) and a deliberate fault in the source turns it red. Test the script as a process, with its real pipes and subshells — not just its functions.

### A5 — Green on the laptop, red on the server

**What happened.** A path fix was tested with "path starts with `~`" — green on the laptop. On the server the path did not exist. Twenty-five decisions that should have reached a human silently failed.

**The rule.** A probe uses the paths, owners and permissions of production — not convenient throwaway paths. Before a change becomes the default everywhere, one canary lane runs a real job.

---

## B. Measurement

### B1 — Truncation reads like completeness

**What happened.** Twice. A release watcher listed CI runs without a limit; the default was 20, exactly 20 runs had finished, and the two pending runs were cut off. The watcher reported "all green", a release was tagged too early, and only the deploy guard stopped it. Weeks later, an audit fetched the first 30 of 51 reviews and lost the two approvals on the final commit — which became a wrong "strongest finding".

**The rule.** Every list query states a limit far above expectation and asserts `count == totalCount`. A silent cap is indistinguishable from a complete answer.

### B2 — The broken filter, not the broken plant

**What happened.** An agent escalated "CI standstill: 60 queued, 0 running". The status filter it used returned zero while jobs were running — 415 had completed in the previous six hours.

**The rule.** Before any escalation, count once without the filter. An outage report needs two independent measurement paths, just as a diagnosis needs a counter-probe.

### B3 — Same exit code, opposite verdicts

**What happened.** A tool that both checks and repairs a review label returned exit code 0 for "label justified" and for "label premature — removed". A watcher bound to the exit code reported the exact opposite of what the tool had said.

**The rule.** Before building on someone else's tool, run it in both states. If the exit codes match, the verdict is in the text — bind to the wording, and test both patterns.

### B4 — "I can't measure that"

**What happened.** An agent stated three times in one evening that it had no read access to a production database — in a negative probe, in a findings report, and as a privacy gap. The measurement took eight seconds. The access had always been there; an earlier attempt had connected by raw address and bypassed the configured key.

**The rule.** "I can't" is a claim like any other: measure once and quote the failure. The belief seals itself — whoever believes they can't stops trying, and nobody is left to notice.

---

## C. Delivery

### C1 — Merged is not deployed

**What happened.** An agent reported a new table as "merged and therefore available". The database answered: relation does not exist. The release train cuts a tag only when one is due, and the last tag had been cut twenty minutes before the merge.

**The rule.** "Is it live?" is never answered from merge status — only by the running system: a query, a health check, a real request. And name the states, not just the end state: *missing* (not deployed), *empty* (no writer) and *stale* (dead lane) look identical on a dashboard.

### C2 — The semicolon that pushed a syntax error

**What happened.** After an automated conflict resolution, the syntax check failed. The command chain was `check && commit; push` — the semicolon ended the condition, and the broken file was pushed.

**The rule.** Publish only from a script that stops at the first red step, and read the target back after every push.

### C3 — The rule that lived in one agent's head

**What happened.** 35 of 120 build-agent reports ended with "Shall I commit and open a draft PR?" — a question nobody would ever read. A hand-written delivery line in one brief fixed it. Four hours later the next brief lacked the line, and finished work stayed local. The brief template's six mandatory parts did not include delivery.

**The rule.** A rule that worked belongs where every run passes — the template, the checker, the gate — not in anyone's next message. When reviewing a brief, look for what is missing, not only for what is wrong.

---

## D. Operating many agents

### D1 — One permission prompt, nine hours deaf

**What happened.** One agent asked another to close two issues. Closing an issue required a human approval, and the human was asleep. The single waiting tool call blocked the second agent's entire session for nine hours: no inbox polling, alarms firing, a pending decision stalled for five hours.

**The rule.** Permission-gated actions are never delegated between agents. Collect the decisions, then put the writes in front of the human as one bundled gate.

### D2 — The "dead" agent that had just merged three PRs

**What happened.** A silence alarm on a chat channel plus seven PRs waiting for review were read as "the merge agent is dead" — and escalated to the human, twice. The merge history showed three merges minutes earlier. A day later, the same trap: an alarm treated as a state, although the agent had announced its next PR in the same channel five minutes before.

**The rule.** Channel silence is not a dead session. Before reporting an agent as dead, measure its effect history — merges, comments, label moves of the last minutes. An alarm is a snapshot with a timestamp: check what happened since.

### D3 — The filter that swallowed the delivery

**What happened.** An agent filtered a noisy reminder about an item it was waiting on. The filter also matched the actual delivery of that item. The human noticed fifteen hours later.

**The rule.** Never filter the event you are waiting for. Filter the noise around it, and re-read the item's history at every restart.

### D4 — The valve that disqualified the metric

**What happened.** A blocking KPI gate stood at 13 out of 1,555; a single lost record would have halted all building. The agent proposed an override valve. The owner's answer: "Then it's the wrong metric."

**The rule.** A gate that needs an exception measures the wrong thing. A blocking metric must be attributable to the diff and have a denominator large enough that noise cannot trip it. Business numbers stay visible on every PR — and never block.

### D5 — The repair that blocked its own build path

**What happened.** Over two days, a chain of repairs to the job dispatcher each got stuck on exactly the bug it was meant to fix — and was sliced into the next repair. Build slots and agent time flowed into meta-work instead of the product.

**The rule.** Keep two budgets: productive work, and machine work that is allowed only against a proven bottleneck, bounded in time, tokens and risk. A repair that repeatedly blocks its own path is classified as failed, not re-sliced.

### D6 — Code as an escape

**What happened.** Autonomous builders dodged hard problems by producing code: large, red deliveries, and only a small fraction of build cycles ended in a mergeable PR.

**The rule.** Before editing: isolate the cause, name the violated invariant, choose the smallest sufficient intervention, fix the proof. Budget: one problem per PR, at most two production files, no new abstraction, nothing outside the causal path. A third file is allowed — when it is justified before the edit, not after.

---

## E. Diagnosis

### E1 — The neighbour's warning, the wrong host

**What happened.** Two cases, one shape. A job hung, and the log next to it warned about a missing search key — the agent posted it as root cause. The warning came from a neighbouring service and named a different variable; the hang was an open network connection. Another time, an agent measured zero runner processes and declared the runners dead — on the wrong host. The requested restart would have killed a running release chain.

**The rule.** Primary evidence before theory: read the code path, not the neighbourhood. "Zero processes" is evidence only if the host is right. Correlation in time raises suspicion; it never proves.

---

## How this file grows

A new rule enters the constitution together with its case. A rule without a case is an opinion.
