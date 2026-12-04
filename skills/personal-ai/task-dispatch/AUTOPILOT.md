# Autopilot

Runs the whole task graph from `tasks.md` without asking between rows. The user picked
it in Step 3. Report each completed job or row as described under
[Run updates](SKILL.md#run-updates).

## Loop

1. **Batch**: take the frontier and keep only rows whose files (from the `Files:`
   footnote) are disjoint from each other; rows sharing a file wait for a later batch.
   A row missing from the `Files:` footnote runs in a batch of its own, and so does a
   skill row, since its skill runs in the main context.
2. **Dispatch**: a skill row runs as in SKILL.md Step 4 item 1. Dispatch every other
   row in the batch to its own `Agent` in parallel, in the background, each with a
   fresh context window. Every row pointer carries `no-commit` (parallel commits
   collide on the git index). Agents other than Implementer/Verifier get the inline
   contract from SKILL.md Step 4 item 1. Record pre-existing edits before each
   file-editing row starts, as in Step 4.
3. **Verify**: as each row reports, dispatch `Verifier` on it if the row edits files
   and its skill's steps have not already run Verifier.
   - All applicable Verifier axes pass: follow the Row commits rule in [SKILL.md](SKILL.md#row-commits), then
     mark the row `done`.
   - Fail: mark it `blocked: <evidence>`. Mark dependent rows `blocked`, citing the
     failed prerequisite.
   - Read-only row: mark it `done` on its report. On failure, use the same blocked rule.
   Record run folders and temporary scripts in the ledger with the producer’s host,
   then report the status list.
4. **Refresh**: recompute the frontier and run the next batch.

The loop is done when the frontier is empty and every row is `done` or `blocked`.

## Final report

Dispatch one `Verifier` over all `done` rows together (Spec axis across the whole
table), then show the table with its final status column and the Verifier's findings.
Continue with [Step 5](SKILL.md#step-5---close).
