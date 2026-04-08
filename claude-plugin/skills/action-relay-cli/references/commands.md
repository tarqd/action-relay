# action-relay CLI reference

Detailed reference for every `action-relay` subcommand and flag. Load this when writing a non-obvious invocation or when a flag's behavior is ambiguous.

Content here assumes `action-relay` is on `PATH`. If it's not, invoke it by absolute path (`./.build/debug/action-relay` from the repo root, or a `build.sh`-produced binary).

## Top-level

```
action-relay [--version] [-h|--help] <subcommand>
```

- `--version` prints the binary version and exits.
- No subcommand defaults to `serve` (starts the MCP server in Cherri-only mode).

Subcommands: `run`, `generate`, `serve`.

---

## `action-relay generate <app> [-o FILE]`

Emits Cherri action definitions for an installed macOS app by reading its `Metadata.appintents/extract.actionsdata` file.

### Arguments

- `<app>` — Resolved in this order:
  1. Exact human name (matched against `CFBundleName` / `CFBundleDisplayName`). Case-sensitive match preferred, case-insensitive fallback.
  2. Bundle identifier (e.g. `com.apple.Notes`).
  3. Absolute path to a `.app` bundle (e.g. `/Applications/Ghostty.app`).

### Options

- `-o`, `--output <path>` — Write to `<path>` instead of `<slug>-actions.cherri` in the current directory. Parent directory must already exist. The file is overwritten without prompting.

### Output format

One `.cherri` file containing only action definitions (no executable code). See the "Generated-library anatomy" section in the parent SKILL.md for the structure.

Actions with `isDiscoverable: false` in the source metadata are skipped. Enum cases and entity type names are emitted as comment hints above each action block.

### Exit codes

- `0` — success
- `1` — app not found, metadata file missing, or JSON parse error
- non-zero — see stderr for a descriptive message

### Common failure modes

- `Error: App not found: <name>` — the human name doesn't match any installed app. Try the bundle ID or the full `.app` path.
- `Error: No App Intents metadata at ...` — the app exists but doesn't ship App Intents. Nothing to generate; re-plan around Cherri stdlib or a different app.
- No output file produced but exit 0 — the metadata is valid but contains zero discoverable actions. Some apps ship only entity queries or assistant-only intents.

---

## `action-relay run <script> [flags]`

Compiles a `.cherri` source file to a raw workflow plist and executes it via the BackgroundShortcutRunner XPC service.

### Arguments

- `<script>` — Path to a `.cherri` source file. Can be absolute or relative to cwd. Tilde expansion is supported.

### Options

- `--timeout <seconds>` — Execution timeout. Default 30. The timeout applies to the XPC round-trip after compilation; compile time is not counted.
- `--output <path>` — Write the workflow's output to `<path>` instead of stdout. The file is overwritten. If the workflow produces multiple output lines, they are joined with newlines.
- `--input <text>` — Pass a text value to the workflow as its `ShortcutInput`. See "Input mapping" below.
- `--input-file <path>` — Pass a file to the workflow. Repeatable for multiple files. Relative paths are resolved against cwd; tilde is expanded.
- `--input-stdin` — Read a text value from stdin and pass it as `ShortcutInput`. Cannot be combined meaningfully with `--input` (both produce text; the last-wins rule is undefined — don't combine).
- `--compile-only` — Write the compiled `.shortcut` file next to the source and exit. No execution. Use this for fast syntax-error feedback.

### Input mapping

| Invocation | What `ShortcutInput` becomes inside the script |
|---|---|
| (no input flags) | `nil` |
| `--input "hello"` | `NSString` ("hello") wrapped in a `WFContentCollection` |
| `--input-file a.pdf` | `NSURL` pointing to a.pdf, in a single-item `WFContentCollection` |
| `--input-file a.pdf --input-file b.pdf` | `WFContentCollection` with two `NSURL` items |
| `--input-stdin` | `NSString` read from stdin |
| mixed `--input` + `--input-file` | `WFContentCollection` with text + file items in that order |

Whatever is passed must be wrapped as a `WFContentCollection` for the XPC runner — this is handled by `IntentExecutor.wrapAsContentCollection`. Passing bare values crashes `BackgroundShortcutRunner` with `-[__NSCFString requiredResourcesForContent]: unrecognized selector`.

### Exit codes

- `0` — success, output (if any) on stdout or in `--output` file
- `1` — compile error, execution error, timeout, or runner-reported shortcut error

### Output discipline

- Stdout receives only the workflow's output, one line per `show(...)`-style result or the final action's return value.
- Stderr receives compile errors, execution errors, and CLI errors.
- `--output FILE` redirects stdout content only; stderr still goes to stderr.
- Shortcut errors (from inside the workflow) are prefixed `Shortcut error: ` on stderr.

### Known runtime requirements

- `action-relay` must be signed with the `com.apple.shortcuts.background-running` entitlement for the raw-plist XPC path to work. The `build.sh` script handles this when AMFI is disabled. Without it, expect "not entitled" errors from the XPC runner.
- Shell actions (`runShellScript`) inside a script are additionally gated by the macOS Shortcuts "Allow Running Scripts" toggle. Finder actions (`saveFile`, `openFile`) are NOT gated by this.

---

## `action-relay serve [<app>] [--list]`

Starts an MCP server on stdio that exposes:

- One MCP tool per discoverable App Intent of `<app>` (if provided).
- One `run_cherri_script` tool that compiles and executes arbitrary Cherri source, with the app's generated action definitions **auto-prepended** to every script.
- Entity-query tools (`find_<EntityType>`) for each entity type the app exposes.

### Arguments

- `<app>` *(optional)* — Resolved the same way as in `generate`. If omitted, the server starts in Cherri-only mode: only the `run_cherri_script` tool is exposed, with no app-specific actions or entity queries.

### Options

- `--list` — Do NOT start a server. Instead, print the full tool list as JSON and exit. Useful for:
  - Inspecting what's available without reading a generated file
  - Piping to `jq` for counts, name lookups, schema extraction
  - Sanity-checking that an app's intents were parsed correctly after a Discovery.swift change

### Examples

```bash
# Dump tools as JSON (no server)
action-relay serve Notes --list | jq '.[] | {name, description}'

# Count discoverable intents
action-relay serve Mail --list | jq 'length'

# Find an intent by substring
action-relay serve Reminders --list | jq '.[] | select(.name | test("Reminder"))'

# Start the server (for an MCP client to connect to)
action-relay serve Notes

# Cherri-only mode (no app intents, just the composition tool)
action-relay serve
```

### Differences from `run`

- `serve` is persistent (stdio MCP server); `run` is one-shot.
- In `serve` mode with an app, `run_cherri_script` auto-prepends generated action definitions. In `run` mode, the script must `#include` its libraries explicitly.
- `serve --list` is the only way to see what MCP tools an app will produce without starting a server.

---

## Debugging workflow

When `action-relay run` fails, isolate the failure layer:

1. **Compile error?** Add `--compile-only` to confirm. If it reproduces, the script is the problem — read the error location literally.
2. **Compile succeeds but execution fails?** The error message distinguishes:
   - `Execution error: <XPC error>` — XPC layer problem (connection, entitlements, framework loading).
   - `Shortcut error: <message>` — the workflow ran and Apple's runner reported an error. This is the most common failure mode and usually indicates a parameter mismatch, missing entity, or an action that needs the Shortcuts scripting toggle.
3. **Execution succeeds, output is empty?** The last action produced no output. Append a `show(...)` or `text(...)` to force an explicit return value.
4. **Execution succeeds but wrong result?** The script logic is wrong. Re-read each action's signature (`cherri --action=<name>`) and the generated file's param hints.

Never retry the same failing command without changing something — exit 1 is deterministic under the same inputs.
