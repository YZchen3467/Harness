# Feature format

Output for a tool feature. Answer in one pass and write no files; when the user asks to save, follow the suggestion step in [PROJECT-FORMAT.md](./PROJECT-FORMAT.md#persistence).

## Sources

Ground every claim in the first source that covers it, in this order:

1. Docs in the workspace (README, docs folders, man pages, header comments of the tool's scripts). Locate them by grepping the workspace for the feature name; do not ask the user for the path.
2. For HAPS or ProtoCompiler topics only: the spec repo `~/SPEC_MD` (for example `~/SPEC_MD/haps100_4f_manual/`), located the same way by grepping for the feature name.
3. The tool's own `--help` or `-help`, run live only after the user approves; ask in the same message as the target confirmation when possible, and skip this source if declined.
4. Logs and reports in the workspace (for example `*.log`, `*.rpt`) as evidence of how the feature is actually used or what it produced.
5. Official web documentation.
6. The flow as practised in the current workspace (scripts, config files).

**Cite** each claim with its source (file and section, command, or URL). When no source covers a claim, label it `no source` and continue; never stop to ask the user because of a missing source.

## Sections

1. **What it is**: one sentence.
2. **When to use it**: the situation that calls for it, and the nearest alternative.
3. **Syntax and options**: each option with its meaning and default.
4. **Example**: one minimal, runnable case, preferably taken from the current workspace.
5. **Pitfalls**: behaviour that surprises a first-time user.
6. **Sources**: the cited list.

Done when every claim in sections 1-5 carries a cite or a `no source` label, without having asked the user about a missing source.
