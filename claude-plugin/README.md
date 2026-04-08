# action-relay plugin

Claude Code plugin for [action-relay](../README.md) — a tool that bridges Apple App Intents and Cherri scripts into LLM-callable workflows on macOS.

## Skills

- **cherri-run** *(user-invokable)* — Orchestration skill that drives the full pipeline from a natural-language task to a running workflow: decomposes the task, identifies apps and actions, generates libraries, composes the Cherri script, compile-checks it, and executes it via `action-relay run`. Invoke with `/cherri-run <task>` or phrases like "turn this into a cherri workflow".
- **action-relay-cli** — Reference and workflow for using the `action-relay` binary itself: `run`, `generate`, and `serve` subcommands, flag reference, the app/action identification process, and the mechanics of going from a task to the right library/script combination. Use this when generating Cherri action libraries, listing MCP tools, or picking which macOS app owns a piece of functionality.
- **cherri-script** — Guides Claude through writing, debugging, and executing [Cherri](https://cherrilang.org/) scripts that compile to Apple Shortcuts and run via `action-relay run`. Use this when a task calls for a dynamic, code-mode workflow rather than a single App Intent call.
- **parse-app-intents** — Helps Claude read `extract.actionsdata` JSON directly from `.app` bundles to investigate, decode, or debug App Intent metadata. Covers the full schema, value-type wrappers, mangled Swift names, working `jq`/`python3` recipes, and the relationship between the on-disk format and `Sources/action-relay/Discovery.swift` (including current parser gaps).

More skills will be added as the toolchain grows (MCP serving, dylib injection, etc.).

## Install (local dev)

From inside Claude Code:

```
/plugin install /Users/tarq/Development/action-relay/claude-plugin
```

## Requirements

- macOS (Apple Silicon)
- `action-relay` built and on `PATH` (see repo `build.sh`)
- `cherri` compiler — `brew tap electrikmilk/cherri && brew install electrikmilk/cherri/cherri`

Skill content authored against Cherri **v2.1.1**. If your local version differs significantly, regenerate the references against upstream docs.
