---
name: run-reclaim
description: Reclaim disk after a task - judge each run-ledger entry (run folders, /tmp scripts) keep or delete, delete the delete ones, report both.
disable-model-invocation: true
---

The ledger format and where ledgers live are in [LEDGER.md](LEDGER.md). An argument is a
task file path. Without one, collect the ledgers at the locations listed in
LEDGER.md. Run disk inspection and deletion on the Linux host where the
entries were created. The skill
decides and deletes on its own judgement, then reports; the user reads the report.

## Step 1 - Collect

Read each ledger and take every entry on the current Linux host (compare the
`Host` value with `hostname`) that is not yet `kept` or `deleted`. Leave entries
from other hosts and entries without a host untouched. An entry whose path
is gone is marked `deleted` with reason `gone`. An entry whose task table has a row
still not `done`, `blocked`, or `dropped`, or whose `Outcome` is `running`, is a
**live** entry: it stays out of reclaim. Measure every remaining entry with `du -sh`.

Done when every entry is gone, live, or carries its size.

## Step 2 - Judge

Use an entry’s `Proposal` when the evidence supports it. For the rest, read the run's logs or the script
as far as the judgement needs:

- **keep**: a run still needed to fix a critical failure, the best run of its row, a
  deliverable, a script worth rerunning (takes its inputs as arguments or serves
  beyond this task);
- **delete**: a run superseded by a later one, the worst of its row, a run that is not
  what the task wanted, a one-off script.

An entry the evidence cannot settle is **keep**.

Done when every reclaimed entry has a decision and a reason.

## Step 3 - Delete

Delete each **delete** entry with `rm -rf -- <path>` once it passes every guard;
an entry that fails one is kept, with the guard as its reason:

- you own it (`stat -c %U`);
- git tracks nothing under it (`git -C <dir> ls-files -- <path>` prints nothing);
- it is not a workspace root, your home, or a folder holding a task file.

In each ledger, mark the deleted entries `deleted` and the rest `kept`.

Done when every delete entry is gone or kept with its guard, and every reclaimed entry
reads `kept` or `deleted`.

## Step 4 - Report

Show the result table, grouped by task file, then the space reclaimed:

```
| Path | Row | Outcome | Size | Result | Reason |
```

Done when every reclaimed entry and every live entry has a line.
