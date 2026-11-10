---
name: explain-it
description: Explain anything in the current workspace the user does not understand - a tool feature (command, option, script function, report field) or a project and its files - grounded in docs, live help and workspace logs/reports. Read-only. Use for "what does X do", "explain this", "這是什麼", "看不懂", "解釋一下".
argument-hint: "What to explain (optional - defaults to the selection, active file, or last terminal command)"
disable-model-invocation: true
---

Explain the target so the user can read and use it unaided.

Stay read-only throughout: never edit project files, never dispatch an editing subagent such as Implementer, and ask the user before running any command.

1. Infer the target in this order: the user's text, the editor selection, the active file, the last terminal command and its output. State it in one line ("I read this as: explain X") and ask the user to confirm or correct it; ask an open question instead when all four are empty. Done when the user confirms the target.
2. If the confirmed target is plain source code with no tool or project context, explain it briefly and stop.
3. Otherwise classify it as a **feature** (a command, option, or capability of a tool) or a **project** (a workspace and its files). Done when the classification is stated in one line.
4. Read the format file for the branch: [FEATURE-FORMAT.md](./FEATURE-FORMAT.md) for a feature, [PROJECT-FORMAT.md](./PROJECT-FORMAT.md) for a project. Deliver the explanation in its section order, grounded in the sources it names.
