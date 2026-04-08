# Executing Cherri Scripts via action-relay

## The compile-execute pipeline

```
foo.cherri  →  cherri --skip-sign  →  foo_unsigned.shortcut (XML plist)  →  XPC → BackgroundShortcutRunner  →  output
```

`action-relay run` wraps the entire pipeline. You almost never invoke `cherri` directly.

## Commands

### `action-relay run <script.cherri>` — compile and execute

```bash
action-relay run script.cherri
action-relay run script.cherri --input "hello world"
action-relay run script.cherri --input-file ~/photo.jpg
action-relay run script.cherri --input-file a.pdf --input-file b.pdf
echo "from stdin" | action-relay run script.cherri --input-stdin
action-relay run script.cherri --output /tmp/result.txt
action-relay run script.cherri --timeout 60
```

Flags:

| Flag | Meaning |
|---|---|
| `--input <text>` | Pass text input. Inside the script: `@x = ShortcutInput` (becomes an `NSString`) |
| `--input-file <path>` | Pass a file URL. Repeatable for multiple files |
| `--input-stdin` | Read text input from stdin |
| `--output <path>` | Write result to file instead of stdout |
| `--timeout <sec>` | Execution timeout (default 30) |
| `--compile-only` | Compile to `.shortcut` but do NOT execute. **Use this for syntax validation.** |

### Input mapping rules

| Combination | What `ShortcutInput` becomes |
|---|---|
| no flags | nil |
| `--input "x"` | `NSString` |
| `--input-file a` | single `NSURL` |
| `--input-file a --input-file b` | `NSArray<NSURL>` |
| `--input "x" --input-file a` | `NSArray` (mixed) |

### `action-relay generate <App>` — discover app actions

Generates a `.cherri` file containing custom action definitions for every App Intent that an installed app exposes. Use this when the standard library doesn't cover what you need and you want to drive a real app (Notes, Reminders, UTM, custom apps).

```bash
action-relay generate Notes -o notes-actions.cherri
action-relay generate UTM
action-relay generate "ActionRelayExample"
```

Then `#include` the file from your script:

```cherri
#include "notes-actions.cherri"

createNote("Meeting notes", "Discussed timeline", "Work")
```

In MCP mode (`action-relay serve <App>`) the definitions are auto-prepended to every script — no `#include` needed.

## The write/test loop

Iterate in this order — never skip steps:

1. **Draft** — write the script. Keep the first iteration small (one or two actions). Build up.
2. **Compile-only check** — `action-relay run script.cherri --compile-only`. This catches syntax errors fast without touching the runner.
3. **Read the compiler error** — Cherri error messages name a line and column. Open the file, look at that line, fix.
4. **Execute** — `action-relay run script.cherri [--input ...]`. The output you see comes from the script's last action (the implicit return).
5. **Inspect output** — empty output usually means the last action returned nothing. End the script with a `show(...)` action (or any explicit-value action) if you want to see something.

## Reading compiler errors

The Cherri compiler writes errors to stderr in this shape:

```
Cherri compilation failed (exit 1):
  ...
```

Common patterns:

- `unexpected token` → check brackets/parentheses balance, missing comma, stray quote
- `undefined variable` → forgot to declare with `@`, or scope issue (variable inside an `if` block)
- `unknown action` → check spelling, check whether the action lives in stdlib or needs an `#include` from a generated app-actions file
- `unexpected type` → action expects a different type; consult `references/stdlib-*.md` for the signature

## Reading execution errors

If `--compile-only` succeeds but `run` fails, the error comes from the runner, not the compiler:

- `Shortcut error: ...` → an action failed at runtime (e.g., file not found, permission denied, app not installed)
- `Execution error: ...` → XPC-level failure; usually means the runner couldn't even start

## Side-effect files

`cherri --skip-sign` writes several files next to the source. `action-relay run` cleans them up automatically. `--compile-only` writes only `<basename>.shortcut` and leaves it for inspection.

## Capturing output explicitly

Cherri's "implicit return" is the result of the last action. To force a specific output, end with an action that emits the value you want:

```cherri
@result = "the answer is {answer}"
show("{result}")
```

`show(...)` is fine for most debugging. For functions, use `output(...)` to return a value from inside the function body.
