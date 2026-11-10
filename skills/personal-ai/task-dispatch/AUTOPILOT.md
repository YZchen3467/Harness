# Autopilot

Runs the whole task graph from `tasks.md` without asking between rows. The user picked
it in Step 3, so their next decision point is the final report.

## Before starting

Estimate the cost: 2 requests per remaining row (Implementer + Verifier) + 1 final
Verifier. If that pushes the budget past 50, ask before starting.

## Loop

1. **Batch**: take the frontier and keep only rows whose files (from the `Files:`
   footnote) are disjoint from each other; rows sharing a file wait for a later batch.
   A row missing from the `Files:` footnote runs in a batch of its own.
2. **Implement**: dispatch every row in the batch to `Implementer` in parallel, in the
   background, each with a fresh context window, passing the `tasks.md` path, the row
   number and `no-commit` (parallel commits collide on the git index).
3. **Verify**: as each Implementer returns, dispatch `Verifier` on its row.
   - Pass: commit that row's files from the main context (`git add <row files>`,
     message `task #<n>: <Task>`), mark it `done`.
   - Fail: mark it `blocked: <evidence>`; every row that depends on it stays blocked.
4. **Refresh**: recompute the frontier and run the next batch.

The loop is done when the frontier is empty and every row is `done` or `blocked`.

## Final report

Dispatch one `Verifier` over all `done` rows together (Spec axis across the whole
table), then show the table with its final status column and the Verifier's findings.
