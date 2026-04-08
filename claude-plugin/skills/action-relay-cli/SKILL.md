---
name: action-relay-cli
description: Use when a task requires driving the `action-relay` binary directly — generating Cherri action libraries from installed macOS apps, starting the MCP server in serve mode, running Cherri scripts with input, listing discovered tools, or figuring out which macOS app (and which of its App Intents) can accomplish a given task. Triggered by phrases like "generate a library for <app>", "how do I run this cherri script", "list the tools action-relay exposes for <app>", "which app has an action that does X", "discover <app>'s intents", "serve action-relay for <app>", or any task that needs to go from "natural-language goal" to "a compiled, runnable Cherri workflow".
---

# action-relay-cli

## When to use this skill

Use this skill when any of the following apply:

- Writing or debugging a `action-relay run` / `action-relay generate` / `action-relay serve` invocation.
- Going from a user's high-level task ("take the article I'm reading and put it in Books") to a concrete plan of **which apps and actions to call**.
- Generating a Cherri action-definition library (`*-actions.cherri`) for an installed macOS app so a workflow script can call it by name.
- Listing or inspecting the MCP tools that `action-relay serve` exposes for an app.
- Identifying the correct `.app` bundle to target when the user gives only an informal app name.

For writing the actual Cherri code (syntax, control flow, stdlib actions), use the **cherri-script** skill. For parsing raw `extract.actionsdata` JSON, use **parse-app-intents**. This skill is the glue layer: *how to use the CLI, and how to pick what to target with it*.

## The three subcommands at a glance

```
action-relay <subcommand>
```

| Subcommand | Purpose | When to use |
|---|---|---|
| `generate <app> [-o FILE]` | Emit Cherri action definitions for an installed app | Before writing a script that needs actions from a specific app |
| `run <script.cherri> [flags]` | Compile and execute a Cherri script | To actually run a workflow (with or without input) |
| `serve [<app>] [--list]` | Start MCP server exposing App Intent tools + Cherri execution | To expose an app's intents to an MCP client, or to list available tools as JSON |

Flag and exit-code details live in `references/commands.md` — load that when writing non-trivial invocations.

## The identification workflow (task → runnable script)

This is **the single most important procedure in this skill**. Given a user task, follow it in order. Don't skip steps.

1. **Decompose the task into atomic steps.** Each step should correspond to one Shortcut action. Example task: *"Take the current Safari article, make a PDF, add it to Books."* Steps: (a) get current Safari URL, (b) extract article from webpage, (c) render as PDF, (d) save the PDF, (e) open in Books.
2. **For each step, check the Cherri stdlib first.** Run `cherri --action=<name>` for a fuzzy match, or `cherri --docs=<category>` for a whole category. Stdlib actions are always preferred — they're ~300 pre-tested Shortcuts primitives and don't need any generation step. The category→action map lives in `references/identification.md`.
3. **For steps the stdlib doesn't cover, identify the owning macOS app.** Which app's App Intents would expose this functionality? If the user named the app, trust them. Otherwise, the mapping heuristics (Notes/Reminders/Mail are built-in, third-party apps with Shortcuts support are the main candidates) are in `references/identification.md`.
4. **Check whether the app actually has App Intents.** Fast check: `find "/Applications/<App>.app" "/System/Applications/<App>.app" -name extract.actionsdata 2>/dev/null`. If nothing comes back, the app has no discoverable App Intents — re-plan the step using stdlib, a shell action, or a different app.
5. **Generate the library.** `action-relay generate <App> -o <slug>-actions.cherri`. The tool resolves the app by human name, bundle ID, or path. Use `-o` to name the file explicitly; the script will `#include "<slug>-actions.cherri"` by that path.
6. **Read the generated file** to find the action for the step. Look at the function-name comments (`// <description>`) and the `// - <param>: one of: ...` hint lines. Required params are positional without `?`; optional are prefixed with `?`. Entity params show as `variable <name>: '<key>'` with a `// - <name>: entity ID for <Type>` hint — these almost always need a declared variable, not a literal (see cherri-script skill pitfalls).
7. **Compose the script** (see cherri-script skill for syntax). Include stdlib categories at the top, then `#include` any generated libraries, then write the workflow.
8. **Compile-only before executing.** `action-relay run <script>.cherri --compile-only` catches syntax errors and missing includes without invoking the runner. Read the compile error literally — line/column numbers are accurate.
9. **Execute.** `action-relay run <script>.cherri [--input ... | --input-file ... | --input-stdin]`. If output is empty, the last action returned nothing — append a `show(...)` or a final `text(...)` to force an explicit return.

If a step fails, do NOT silently swap the approach. Tell the user what broke, what you tried, and which step of the workflow needs a different plan.

## Quick invocation patterns

```bash
# Library for an app — use human name, bundle ID, or bundle path interchangeably
action-relay generate Notes -o notes-actions.cherri
action-relay generate com.apple.Notes -o notes-actions.cherri
action-relay generate /Applications/Ghostty.app -o ghostty-actions.cherri

# Compile-only check (fast feedback loop — ALWAYS do this first)
action-relay run script.cherri --compile-only

# Run with various input shapes
action-relay run script.cherri                              # no input
action-relay run script.cherri --input "hello"              # text
action-relay run script.cherri --input-file ~/photo.jpg     # single file
action-relay run script.cherri --input-file a.pdf --input-file b.pdf  # multiple files
echo "stdin text" | action-relay run script.cherri --input-stdin

# Run and capture output to a file instead of stdout
action-relay run script.cherri --output /tmp/result.txt

# Start MCP server for an app (stdio transport)
action-relay serve Notes

# Dump the MCP tool schemas as JSON (no server started)
action-relay serve Notes --list | jq '.[] | .name'
action-relay serve --list                    # Cherri-only (no app intents)
```

## Generated-library anatomy

`action-relay generate <App>` produces a file like:

```cherri
// Auto-generated Cherri action definitions for <AppName>
// Bundle: <bundle-id>

// <human description>
//   - <param>: one of: valA, valB, valC          ← enum cases (hints ONLY, emitted above the action)
//   - <param>: entity ID for <TypeName>          ← entity params — expect a variable reference
action '<bundle-id>.<IntentName>' <camelCaseName>(
    text title: 'title',
    text ?body: 'body',         ← `?` = optional
    variable ?target: 'target'  ← entity params show as `variable`
): text                         ← explicit output type (if present)
```

**Things to notice when reading a generated file:**

- The identifier inside the single quotes (`'com.apple.Notes.CreateNoteLinkAction'`) is the real App Intent identifier — useful for matching against Apple documentation or raw metadata.
- The camelCase name after the identifier is what the Cherri script calls.
- Required params come first; `?` marks optional.
- The `variable` type means "WF variable reference required" — you cannot pass a string literal for these. Declare a variable first (see cherri-script skill).
- Hint comments above the `action` block list enum cases and entity types so the script author doesn't have to guess.

The generator skips non-discoverable intents by default (`isDiscoverable: false` in the metadata). If an intent is missing from the output, check `parse-app-intents` for how to see the full intent surface.

## Serve mode (MCP) vs Run mode (one-shot)

- `action-relay run <script>` is the workflow-execution path. Use it whenever Claude is composing a one-shot workflow that should execute and return a result. No MCP server involved.
- `action-relay serve <App>` is the MCP server path. Use it when the user wants their Claude Code instance (or any MCP client) to have persistent access to an app's intents as individual tools, *and* a `run_cherri_script` tool for composition.
- `action-relay serve <App> --list` does NOT start a server. It prints the tool list as JSON and exits — ideal for inspecting what's available without reading generated files.
- In serve mode with `<App>`, the generated action definitions are **auto-prepended** to every `run_cherri_script` call, so scripts can call app actions without an `#include`. In run mode (CLI), you must `#include` generated libraries explicitly.

## Output discipline

When finishing an action-relay-cli task:

- Show the user the exact commands you ran, in order.
- If you generated a library, show its path and a brief summary (how many actions, which category of app).
- If you wrote and ran a script, show the script and the output separately.
- If identification was non-obvious (e.g. "I used Ghostty because the user said 'terminal'"), explain the reasoning briefly.

## References — load as needed

| File | When to read |
|---|---|
| `references/commands.md` | Full flag reference for every subcommand, exit codes, input-mapping rules, the entitlement / AMFI note, and what each flag actually does at the XPC layer. Load when writing a non-obvious invocation or when a flag's behavior is ambiguous. |
| `references/identification.md` | The full identification process: stdlib category map, heuristics for picking a macOS app, common failure modes ("the app has no App Intents"), and the end-to-end example of decomposing a natural-language task into a runnable script. Load when the user gives a vague task and the right plan isn't immediately obvious. |

## What this skill does NOT cover

- Cherri language syntax, stdlib action signatures, control flow — use the **cherri-script** skill.
- Reading raw `extract.actionsdata` JSON, decoding wrapper kinds, mangled type names — use **parse-app-intents**.
- Building `action-relay` itself from source, code-signing, entitlements, XPC debugging.
- Writing new slash commands — see the `/cherri-run` command in this plugin for the end-to-end workflow pattern.
