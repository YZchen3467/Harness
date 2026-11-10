# Project format

Output for a workspace project. Record what a reader cannot find by looking at the tree: purpose, format quirks, flow, conventions, pitfalls.

## Start

Read `.notes/INDEX.md` in the workspace if it exists. When a note covers the target, check its date or commit against the current state, then reuse it if still valid; otherwise explain afresh and suggest refreshing the note.

## Sections

1. **Overview**: what the project produces and for whom, in two or three sentences.
2. **Files**: for each directory and file whose purpose or format is not obvious from its name, state the purpose and the format (fields, syntax, producer, consumer).
3. **Flow**: **trace** from the entry point to the final output, naming each file or command in the order it runs and what it hands to the next.
4. **Walkthrough**: for each key file, explain section by section, locating each section by line number or heading.
5. **Pitfalls**: conventions and gotchas that no config file states.

Done when every entry point and key file is covered (directories whose purpose is obvious from their name need not be listed), the flow reaches the final output, and every walkthrough section is located.

## Persistence

Do not write files. End the explanation with a suggestion to save it, giving the proposed path `.notes/<topic>.md` and the line to append to `.notes/INDEX.md`:

```
<topic>.md | one-line summary | <date or commit>
```

Tell the user to switch to Agent mode and ask for the save; write the note and the INDEX line only on that request.

Done when the output ends with the proposed path and INDEX line.
