# Publish gate

Keeps drafts private and internal names out of a public repository. Drafts live in a **private** repository; the public one receives finished states only, as one commit, through this gate:

1. **Positive control** — the scan must find its own canary, or "0 hits" proves nothing.
2. **Exclusion check** — the private directory (with the term list) must really be absent from the export.
3. **Leak scan** — no internal term in the exported tree or in the commit message.
4. **Extra gate** — any command you add, e.g. a parity check, must pass inside the export.
5. **Read-back** — after the push, the public `main` must point at exactly the new commit.

```bash
PUBLIC_REPO=https://github.com/you/public-repo.git examples/publish-gate/publish.sh "Message"         # dry run
PUBLIC_REPO=https://github.com/you/public-repo.git examples/publish-gate/publish.sh --push "Message"  # publish
```

Put your term list in `internal/leak-terms.txt` of the private repository — one extended regular expression per line, case-insensitive, first line a literal canary token. The list itself is a leak: it never leaves the private repository. Other settings are documented at the top of [`publish.sh`](publish.sh).

**Proof that it bites:** [`test.sh`](test.sh) plants six faults and expects each to stop the run, then publishes a clean change and reads it back — hermetic, no network. Every stage of the gate was also removed once on purpose; each removal turns the test red.

Pair it with a repository ruleset on the public side that forbids creating any branch except `main`: a draft branch pushed by mistake is public the moment it exists.
