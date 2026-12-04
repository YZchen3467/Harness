---
name: tmp-cleanup
description: Clean up your stale /tmp entries on this shared host - scan, tag keep/stale, delete only what you confirm.
disable-model-invocation: true
---

[`scripts/tmp-scan`](scripts/tmp-scan) is the single judge of what is live: it lists only the
caller's top-level `/tmp` entries and tags each `keep` or `stale` by its rule list
(`scripts/tmp-scan --help`). Every deletion goes through `tmp-scan --delete`, which re-checks
ownership and liveness on each name at delete time. Other users' entries stay untouched; run
on Linux without `sudo`. The scanner uses `/proc` and `ss`.

An argument is the age threshold in days (`/tmp-cleanup 3` -> `--days 3`; default 1).

## Step 1 - Scan

Run `<skill dir>/scripts/tmp-scan --days <N>` and show the user:

- Counts and KB per tag.
- Every `stale` entry, grouped by reason (`dead-socket`, `pid-dead`, `age>Nd`), with KB and mtime.
- Every `keep recent` entry of 10 MB or more, as a **candidate**: young but large, worth a human
  look (a finished download, an unpacked bundle). Name its likely origin from its name.

Done when every `stale` row and every candidate from the scan appears in what you showed.

## Step 2 - Ask

Ask one multi-select question listing the `stale` reason groups, each candidate by name,
and a "nothing" option. Default to all `stale` groups selected, candidates unselected.

Done when the user answered; "nothing" or a decline ends the skill with no deletion.

## Step 3 - Delete

Run `tmp-scan --delete <names>` with every selected entry name. Pass `--days 0` when the
selection includes a candidate, so its age no longer protects it; `open`, `listening`,
`pid-alive`, `runtime`, `record`, and `whitespace-path` entries stay protected either way.

The script prints `deleted <kb> <name>`, or `skip <reason> <name>` for a name it refused.

## Step 4 - Report

Re-run `tmp-scan --days <N>` and report: entries deleted, KB reclaimed, each skip with
its reason, and the remaining stale count.

Done when every selected name is either gone from the new scan or listed as a skip with its
reason.
