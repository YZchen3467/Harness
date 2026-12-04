# Run ledger

A **run ledger** lists what a task leaves on disk: every run folder a tool run, test, or
farm job creates, and every script written to `/tmp`. It is the `## Run ledger` section
of a task file:

- `<workspace root>/tasks.md`,
- `<session folder>/tasks.md` in a projectless session, or
- `<system temp>/task_record*/<YYYYMMDD-HHMM>-<slug>/tasks.md` when no workspace is open.

Append one line per entry as soon as its producer reports it:

```
| Host | Path | Row | Outcome | Proposal | Reason |
|------|------|-----|---------|----------|--------|
```

- `Host`: hostname reported by the producer on the machine where the path exists.
  Leave it blank if the producer cannot identify the host.
- `Path`: absolute path of the folder or script.
- `Row`: the task table's `#<n>` that produced it, `-` outside a task table.
- `Outcome`: the producer's result word (pass, fail, clean, not clean, blocked, running).
- `Proposal`: `keep` or `delete` from whoever can judge the run (a flow skill knows its
  best and worst runs); blank leaves it to `/run-reclaim`. After reclaim it reads
  `kept` or `deleted`.
- `Reason`: a few words behind the proposal.
