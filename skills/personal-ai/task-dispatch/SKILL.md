---
name: task-dispatch
description: Task list for a request that needs more than one change - break it into rows with dependencies, let the user pick where to start, dispatch rows to subagents. Use for any multi-step or multi-file request, or when the user asks for a task list ("列 task list").
---

The table is a **task graph**: the `Dep` column holds its edges, and the **frontier** is
every row whose `Dep` rows are all done. Subagents read their row from `tasks.md`
through a **context pointer** (path + row number), so the table is the spec.

## Step 0 - Echo

Restate the request in 2-4 Chinese lines, before any tool call:

```
Goal: <what you think they want>
Scope: <what's in>
Out of scope: <what you are deliberately not touching>
Assumptions: <anything you're guessing at; each row gets its own commit unless the user says no commit>
```

Done when the user confirms or corrects it.

## Step 1 - Scan

Reuse facts this session already found. For the rest, dispatch at most one `Explore`
subagent. Done when every row you are about to write can name the files it touches and
whether they sit in a git work tree (`git -C <dir> rev-parse --is-inside-work-tree`).

## Step 2 - Table

```
| # | Task | Problem | Cause | Fix | Check | Agent | Dep |
|---|------|---------|-------|-----|-------|-------|-----|
```

- Each cell is a few-word phrase that adds to its header.
- `Check` is the observable proof the row is done: a command and its expected result
  (`scripts/check-agents.sh` passes, the TSS loads in `ptc -batch` with no error).
- `Agent` is `Implementer` for edits, `Verifier` for checks, `Explore` for research.
- Max 8 rows; more goes to Overflow.
- Close with one footnote line of touched files: `Files: #1 a.py · #3 /tmp/b.md (no-commit)`.
  Mark a row `(no-commit)` when its files sit outside a git work tree or the user said
  no commit; that row stays uncommitted, by its subagent and by the main context alike.

Write the table to `tasks.md` in the session folder (else the OS temp directory) and
show it in chat. Done when both copies match.

## Step 3 - Ask

Ask the user one single-select question: which frontier row to start. Mark one option
recommended with a one-line reason (unblocks the most rows / no dependency / smallest
risk). Add an `autopilot` option when the frontier holds 2+ rows; if picked, follow
[AUTOPILOT.md](AUTOPILOT.md) instead of Step 4.

## Step 4 - Dispatch

The chain is the picked row, preceded by its unfinished `Dep` rows. For each row in
order:

1. Dispatch the row's `Agent` as a subagent with a fresh context window. Pass the
   `tasks.md` path and row number, plus `no-commit` for a `(no-commit)` row; the agent
   contract lives in `agents/<Agent>.agent.md` (commit policy, report format).
2. After an `Implementer` row, dispatch `Verifier` on the same row.
3. Report the result in 1-3 lines and mark the row `done` or `blocked: <evidence>` in
   `tasks.md`.

When a subagent reports it lacked the tools for its row, do the row in the main
context and tell the user that agent's `tools:` list needs fixing.

Done when every row in the chain is marked in `tasks.md` and the new frontier is shown
to the user.

## Overflow (>8 rows)

Show the current phase (<=8 rows). Write the rest to `todo.md` in the workspace root,
same columns plus a leading checkbox, and say how many were deferred ("另有 5 項已入
todo.md"). `todo.md` is the long-lived backlog: tick and edit rows in place as they
finish.

## Budget

Track an estimated Copilot premium-request budget of ~50 for the session: 1 per user
turn + 1 per subagent dispatch, always labelled an estimate. At ~40, report what
remains. Before an action would push the estimate past 50: stop, ask the user how to
proceed, suggest `/handoff` to capture what's done and what's left, and end the turn.
