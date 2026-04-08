---
name: cherri-run
description: Use when the user explicitly invokes `/cherri-run <task>` or asks Claude to "turn this into a Cherri workflow", "automate this as a shortcut", "run this as a cherri script", "build and run a workflow that...", or "use action-relay to do X". Drives the full pipeline from natural-language task to executed workflow by sequencing the action-relay-cli and cherri-script skills. Primarily a **user-invokable** orchestration skill — trigger it when the user wants an end-to-end automation rather than incremental help. For CLI flag lookups or library generation on their own, use action-relay-cli. For Cherri language questions in isolation, use cherri-script.
---

# cherri-run

## When to use this skill

Use this skill when the user wants Claude to **plan and execute a macOS automation task end-to-end as a Cherri workflow**. This is the top-level orchestration skill — it coordinates library generation (via **action-relay-cli**) and script authoring (via **cherri-script**) to get from a natural-language request to a running workflow without ping-ponging through many tool calls.

Invoke this skill when the user:

- Types `/cherri-run <task>` or `/action-relay:cherri-run <task>`.
- Explicitly asks Claude to build and run a workflow ("automate this with action-relay", "write and run a cherri script that…", "turn this into a shortcut workflow").
- Describes a multi-step macOS task that chains apps or mixes control flow with app-specific intents.

Do **not** trigger this skill for:

- Single-action App Intent calls — call the dedicated MCP tool directly.
- Cherri language questions (syntax, stdlib docs) — use the **cherri-script** skill.
- Parsing raw `extract.actionsdata` JSON — use the **parse-app-intents** skill.
- Discovering what intents an app has, *without* running a workflow — use the **action-relay-cli** skill.

## Prerequisites

- `action-relay` is on `PATH` (or known via absolute path).
- `cherri` v2.1.x is installed.
- The task target apps are installed on the host.

If any prerequisite is missing, surface that immediately and stop — don't attempt to run a workflow that will fail at the first command.

## The workflow — follow in order

Each step prevents a distinct failure mode downstream. **Do not skip steps**, and do not collapse them into a single pass. Execute them sequentially.

### Step 1 — Decompose the task

Break the user's request into **atomic steps**, where each step maps to a single Shortcut action (or a small fixed composition of stdlib primitives). Write the decomposition out in the response before touching any tooling.

If a step is ambiguous or depends on user state not specified in the request (*"my usual folder"*, *"the normal recipient"*, *"the article I was reading"*), **stop and ask the user** before proceeding. Do not guess — an ambiguous decomposition compounds into wrong-app / wrong-action errors later.

### Step 2 — Identify apps and actions

Follow the full identification order in the **action-relay-cli** skill's `references/identification.md` (stdlib-first lookup, owning-app heuristics, App Intents existence probe). Load that file before working a non-trivial decomposition — don't re-derive the process from memory.

Record the step→action mapping before moving on. Write it into the response so the user sees the plan *before* any libraries get generated or scripts get written.

### Step 3 — Generate missing libraries

For every app identified in Step 2 that isn't covered by the stdlib:

```bash
action-relay generate <App> -o <slug>-actions.cherri
```

Use a stable lowercase slug (`notes-actions.cherri`, `ghostty-actions.cherri`, `chrome-actions.cherri`). Put all generated files in one directory so `#include` paths stay consistent.

Open each generated file and locate the specific action for each step. Verify:

- **Signature** — required vs optional params (`?` marks optional).
- **Parameter hint comments** — enum cases (`// - param: one of: A, B, C`) and entity types (`// - param: entity ID for Type`).
- **Output type** — the `: text` / `: variable` suffix after the closing paren.

If a required action is missing from the generated file, fall back to the **parse-app-intents** skill to check whether it exists as a non-discoverable intent.

### Step 4 — Compose the Cherri script

Write the script following the fixed structure:

```cherri
// 1. Stdlib category includes (single quotes, no extension)
#include 'actions/<category1>'
#include 'actions/<category2>'

// 2. Generated library includes (double quotes, with .cherri extension)
#include "<slug>-actions.cherri"

// 3. Workflow body
@step1 = firstAction(...)
@step2 = secondAction(@step1)
// ...
```

For syntax rules, stdlib action signatures, and known pitfalls, defer to the **cherri-script** skill — load its cheat sheet and `references/pitfalls.md` while composing. The two rules most commonly violated in orchestrated workflows: comments are `//` not `#`, and variable references in expressions must be prefixed with `@`.

Save the script with a descriptive name (e.g. `/tmp/safari-to-books.cherri` or under the user's cwd).

### Step 5 — Compile-only check

```bash
action-relay run <script>.cherri --compile-only
```

This is fast and catches syntax errors without invoking the XPC runner. If it fails:

1. Read the line and column from the error literally.
2. Open the file at that position and fix the specific problem.
3. Do **not** retry the same command without changing the file.
4. For opaque errors, consult the **cherri-script** skill's `references/pitfalls.md`.

Do not proceed to Step 6 until compile-only succeeds. Do not run the real executor to "see what happens".

### Step 6 — Execute

```bash
action-relay run <script>.cherri [--input ... | --input-file ... | --input-stdin]
```

Pass input only if the task requires it — omit the flag entirely otherwise. Input mapping:

| Flag | Effect inside script |
|---|---|
| (none) | `ShortcutInput` is nil |
| `--input "text"` | `ShortcutInput` is text |
| `--input-file path` | `ShortcutInput` is a file URL |
| `--input-file a --input-file b` | `ShortcutInput` is a list of file URLs |
| `--input-stdin` | `ShortcutInput` is text from stdin |

If execution fails:

- `Execution error: ...` — XPC/runner layer problem (entitlements, framework loading, timeout). See the **action-relay-cli** skill's `references/commands.md` debugging section.
- `Shortcut error: ...` — the workflow ran and Apple's runner reported an error. Common causes: required parameter missing, entity couldn't be resolved (disambiguation prompt), scripting toggle disabled for `runShellScript`, parameter type mismatch.
- Empty output on exit 0 — the last action returned nothing. Append `show(...)` and re-run.

### Step 7 — Report

Summarise clearly in the response:

1. **Outcome** — one or two sentences describing what happened (not the mechanics).
2. **Script** — show the final version of the `.cherri` file.
3. **Commands** — the exact `action-relay generate` and `action-relay run` invocations, in order.
4. **Output** — the workflow's stdout verbatim. If empty, say so and explain why.
5. **Caveats** — if a step was re-planned, a pitfall was hit, or a judgment call was made, mention it briefly.

Do not show runner noise, XPC diagnostics, or intermediate debug output unless the user asks.

## When to stop and ask

Stop the workflow and ask the user **before** touching tooling if any of these apply:

- The task is ambiguous about which app to use and the user didn't specify.
- The task needs credentials, phone numbers, recipient contacts, file paths, or destinations that weren't provided.
- A step identifies a **destructive or externally-visible action** (delete, overwrite, send message, make payment, post publicly) and the user's phrasing was casual rather than explicit consent.
- Multiple reasonable decompositions exist and the trade-offs matter.

Ask once up front rather than recovering from a mis-targeted workflow.

## Output discipline

This is an orchestration skill — the output format matters. When reporting results:

- Lead with the outcome, not the process.
- Show the plan before the code, show the code before the invocation, show the invocation before the output.
- Do not interleave runner noise with the script.
- If a step failed and was recovered, show the final version only — don't replay the debugging session unless the user asks.

## Related skills

- **action-relay-cli** — CLI reference, library generation, app/action identification process. Load its `references/identification.md` when Step 2 is non-trivial and its `references/commands.md` when Step 6 fails.
- **cherri-script** — Cherri language syntax, stdlib action signatures, control flow, pitfalls. Load its references when composing the script in Step 4.
- **parse-app-intents** — Only when Step 3 reveals a gap: an expected action is missing from the generated library and the raw `extract.actionsdata` needs investigation.
