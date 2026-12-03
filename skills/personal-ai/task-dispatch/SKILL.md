---
name: task-dispatch
description: Task list for a request that needs more than one change - break it into rows with dependencies, let the user pick where to start, dispatch rows to subagents or to the skill that owns them. Use for any multi-step or multi-file request, or when the user asks for a task list ("列 task list").
disable-model-invocation: true
---

The table is a **task graph**: the `Dep` column holds its edges, and the **frontier** is
every row whose `Dep` rows are all done. Subagents read their row from `tasks.md`
through a **context pointer** (path + row number), so the table is the spec.

Use the active host's configured dispatch model and reasoning settings. In Copilot,
read `~/.copilot/instructions/dispatch-agent-models.instructions.md` if it exists and is
not in context. In Codex, keep the agent or session defaults unless a supported
override is configured. Omit fields the dispatch tool does not support.

A **skill row** names a skill in its `Skill` column. The skill owns how that row is
done, including which agent runs it; task-dispatch owns the graph, commits, and
`tasks.md`.

## Step 0 - Echo

Restate the request in 2-4 Chinese lines before scanning:

```
Goal: <what you think they want>
Scope: <what's in>
Out of scope: <what you are deliberately not touching>
Assumptions: <anything you're guessing at; each row gets its own commit unless the user says no commit>
```

When scope is clear, continue to Scan. If a material scope choice is unresolved, ask
the user about that choice.

## Step 1 - Scan

Reuse facts this session already found. For the rest, dispatch at most one `Explore`
subagent. Done when every row you are about to write can name the files it touches,
whether they sit in a git work tree (`git -C <dir> rev-parse --is-inside-work-tree`),
and the skill that covers it, if any: one in your skill list whose description matches
the row, or one the user named.

## Step 2 - Table

```
| # | Task | Problem | Cause | Fix | Check | Skill | Agent | Dep |
|---|------|---------|-------|-----|-------|-------|-------|-----|
```

- Each cell is a few-word phrase that adds to its header.
- `Check` is the observable proof the row is done: a command and its expected result
  (`scripts/check-agents.sh` passes, the TSS loads in `ptc -batch` with no error).
- `Skill` is the skill Step 1 found for the row, or `-`.
- `Agent` is `skill` on a skill row. Otherwise it is any installed agent, custom
  (`agents/*.agent.md`) or built-in, picked by description. Defaults: edits
  `Implementer`, checks `Verifier`, research `Explore`. Codex custom roles
  use the installed TOML definitions.
- Max 8 rows; more goes to Overflow.
- Close with one footnote line of touched files: `Files: #1 a.py · #3 /tmp/b.md (no-commit)`.
  Mark a row `(no-commit)` when its files sit outside a git work tree or the user said
  no commit; that row stays uncommitted, by its subagent and by the main context alike.

Write the table to `tasks.md` in the session folder (else the OS temp directory) and
show it in chat. Done when both copies match.

## Step 3 - Select

If the user already chose a row or the whole graph, use that selection. Otherwise,
ask one single-select question: which frontier row to start. Mark one option
recommended with a one-line reason (unblocks the most rows / no dependency / smallest
risk).

When 2+ rows are unfinished, add an `autopilot` option: it runs the whole graph per
[AUTOPILOT.md](AUTOPILOT.md) instead of Step 4.

## Step 4 - Dispatch

The chain is the picked row, preceded by its unfinished `Dep` rows. Run each row
only after all its dependencies are `done`; if a prerequisite is `blocked`, mark
its dependents `blocked` with that evidence instead of dispatching them.

1. Run the row. Before edits, record any pre-existing changes to the row's paths;
   leave those paths out of any row commit.
   - Skill row: load the skill with the row pointer as its argument and follow its
     steps on that row in the main context. A step with a `Runner:` line goes to the
     agent it names, with the hand-off that line states. The row is run when the
     skill's own completion criterion is met.
   - Other row: dispatch the row's `Agent`. For a serial, commit-eligible
     Implementer row, request a commit only if the row is not marked `(no-commit)`.

   Every dispatch gets a fresh context window and the row pointer: the `tasks.md` path
   and row number, plus `no-commit` for a `(no-commit)` row. The task-dispatch contract
   lives in `agents/Implementer.agent.md` and `agents/Verifier.agent.md`; any other
   agent gets it inline: read the row from `tasks.md`, change only that row's files,
   leave committing to the main context, report in under 8 lines what changed and the
   `Check` result.
2. After every file-editing row, dispatch `Verifier` on the same row, unless the
   skill's steps already ran it; read-only rows skip it.
3. A file-editing row passes when all applicable Verifier axes pass. If its agent
   did not commit, use the shared Row commits rule below. Read-only rows never commit.
4. Report the result in 1-3 lines. Mark a passing row `done`, or a failed row
   `blocked: <evidence>`, in `tasks.md`.

When a subagent reports it lacked the tools for its row, do the row in the main
context if you have the needed access, and report which agent capability was missing.

Done when every row in the chain is marked in `tasks.md` and the new frontier is shown
to the user.

## Row commits

If the row is not marked `(no-commit)`, its check passed, and a commit is still needed,
stage only the row's eligible edited files and commit those paths explicitly
(`git commit --only -m "task #<n>: <Task>" -- <row files>`). Exclude paths with
pre-existing edits. If no eligible paths remain, report why no commit was made.

## Overflow (>8 rows)

Show the current phase (<=8 rows). Write the rest to `todo.md` in the workspace root,
same columns plus a leading checkbox, and say how many were deferred ("另有 5 項已入
todo.md"). `todo.md` is the long-lived backlog: tick and edit rows in place as they
finish.
