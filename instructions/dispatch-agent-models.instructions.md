---
description: Per-agent model choices for every subagent dispatch (explore, Implementer, Verifier, any custom agent), in task-dispatch and ad hoc alike
applyTo: "**"
---
# Dispatch agent models

Every subagent dispatch passes the `model` and `reasoning_effort` its agent's line gives:
`<model> <effort>` is those two `task` fields, and `auto` omits both so the agent runs on
the session model. An agent with no line takes `other`. pstack skills read
`pstack-models.instructions.md` instead. Edit these lines by hand; add one per new agent.

```
Implementer: claude-opus-5.5 high
Verifier: claude-opus-5.5 high
explore: claude-opus-5.5 xhigh
other: claude-opus-5.5 high
```

**Match the effort to the task.** Start from the agent's line. For `Implementer` and
`other`, raise the effort one step on the hardest or subtlest task and lower it one step
on a routine mechanical task, on the ladder `xhigh` > `high` > `medium` > `low`; nothing
runs above `xhigh`. `Verifier` and `explore` keep their line.

**Fallback.** A value the tool rejects is never passed again: use the closest valid model
of the same family, else omit `model` and `reasoning_effort`. When the dispatch tool has
no model field (VS Code `runSubagent`), omit both. Name the fallback in your report.
