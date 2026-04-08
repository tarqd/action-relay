---
name: cherri-script
description: Use when the user asks Claude to drive Apple Shortcuts or App Intents through dynamic, code-mode workflows on macOS — writing, compiling, debugging, and executing Cherri scripts via the action-relay CLI. Triggered by phrases like "write a Cherri script", "automate this with a shortcut", "use action-relay to...", "run a workflow that...", or any task that needs branching/looping logic across multiple Shortcut actions rather than a single intent call.
---

# cherri-script

## When to use this skill

Use this skill when the task calls for **dynamic shortcut workflows** rather than a single App Intent invocation:

- The user wants several Shortcut actions chained together with control flow.
- A single App Intent isn't enough — you need branching, loops, variables, or to combine outputs from multiple actions.
- The user explicitly mentions Cherri, "code mode shortcuts", or `action-relay run`.
- You need to drive an installed macOS app (Notes, Reminders, UTM, custom apps) using its App Intents *plus* surrounding logic.

If the task is "just call this one App Intent with these arguments", prefer calling the dedicated MCP tool for that intent (when available) over writing a Cherri script. Cherri is for **composition**.

## What Cherri is

Cherri is a small programming language that compiles to Apple Shortcuts (`.shortcut` binary plist). It supports variables, control flow (`if`/`for`/`repeat`), functions, menus, ~300 built-in stdlib actions, and "raw" / custom action definitions for arbitrary Shortcut and App Intent actions. Source files use the `.cherri` extension.

The references in this skill were authored against **Cherri v2.1.1**. Run `cherri --version` to check the local install. If it differs significantly, syntax in the references may be stale — flag this to the user before relying on it.

The full pipeline:

```
script.cherri  →  cherri --skip-sign  →  XML-plist .shortcut  →  XPC  →  BackgroundShortcutRunner  →  output
```

`action-relay run` wraps the entire pipeline. Always invoke `action-relay run`, never `cherri` directly.

## The write/test loop

This is the **single most important pattern** in this skill. Follow it strictly when iterating on a script:

1. **Draft small.** Start with one or two actions. Resist writing a 30-line script that you can't compile.
2. **Compile-only check.** `action-relay run path/to/script.cherri --compile-only`. This is fast and catches syntax errors without invoking the runner.
3. **Read the compiler error literally.** Cherri reports a line and column. Open the file at that line. Don't guess — look.
4. **Execute.** `action-relay run path/to/script.cherri [--input ...]`.
5. **If output is empty**, your last action returned nothing. Add a `text` action at the end to make the implicit return explicit.

When something compiles but misbehaves at runtime, consult `references/pitfalls.md` before guessing.

## Quick syntax cheat sheet

Just enough to get unstuck without opening references. **Cherri uses C-style syntax**, not Ruby/Python despite some superficial resemblance.

```cherri
// Single-line comment.   /* multi-line comment */
// Comments use // and /* */ — NOT # (which is reserved for #include / #define).

// Optional metadata for the compiled Shortcut
#define glyph smileyFace
#define color yellow

// Stdlib actions live in categories — pull them in with #include 'actions/<category>'
#include 'actions/scripting'
#include 'actions/device'

// Variables — declare with @. They become Shortcut "Set Variable" actions.
@name  = "World"
@count = 42

// Constants — these become magic variables. Prefer const over @ when value won't change.
const greeting = "Hello, {name}! You have {count} items."

// Globals (case-sensitive) — supplied by the runtime
@input = ShortcutInput            // value of --input / --input-file at runtime, or nil
@now   = CurrentDate

// In EXPRESSIONS, prefix variable references with @ — Cherri warns otherwise
@i = 0
@i += 1                           // arithmetic mutators: += -= *= /=
if @i > 3 { ... }                 // not "if i > 3 { ... }"

// Actions are CALLED LIKE FUNCTIONS, not "text foo" or bare statements
alert("hi", "Title")
show("{greeting}")
const battery = getBatteryLevel()

// If/else — first operand of the condition must be a variable reference
if @count > 10 {
    show("many")
} else {
    show("few")
}

// Repeat N times — declares a per-iteration variable instead of using RepeatIndex
@items: array
repeat n for 3 {
    @items += "Item {n}"
}

// For-each over a list / array
@list = list("a", "b", "c")
for item in @list {
    show("got {item}")
}

// Menus — usable as switch-like control flow, with `item "label":` cases
const choice = menu "Pick one" {
    item "A":
        getBatteryLevel()
    item "B":
        getClipboard()
}

// Functions — typed params, explicit return type, output(...) returns from the function
function add(number a, number b): number {
    const s = @a + @b
    output("{s}")
}
const sum = add(2, 3)

// Including custom app-action definitions generated by `action-relay generate <App>`
#include "notes-actions.cherri"   // double quotes for file paths; single quotes for stdlib categories
createNote("Title", "Body", "Folder")
```

**Key foot-guns** (these will bite if you skip this section):

- Comments are `//` and `/* */`. **Not `#`.** `#` is reserved for `#include` / `#define`.
- Actions are function calls with parentheses: `alert("x")`, not `alert "x"`.
- In conditionals, expressions, and arithmetic, **prefix variable references with `@`** (e.g. `@i + 1`, not `i + 1`). The compiler warns otherwise.
- `#include 'actions/<category>'` (single quotes, no extension) pulls in **stdlib** actions. `#include "file.cherri"` (double quotes) pulls in another Cherri file.
- The implicit return is the **last action's output**. To force a specific return value, end with a `show(...)` or another action that produces the value you want.

For anything beyond this cheat sheet, **read the references** — don't guess Cherri syntax from analogy with another language.

## When you need an action that isn't in the stdlib

The stdlib has ~300 actions but doesn't cover most third-party apps. When you need one that isn't there:

1. Run `action-relay generate <AppName> -o app-actions.cherri` to discover what App Intents the app exposes as Cherri actions. Example: `action-relay generate Notes -o notes.cherri`.
2. Read the generated file — it's the source of truth for action signatures and parameter types for that app.
3. `#include "app-actions.cherri"` in your script and call the actions directly.

If the user is running your script in the action-relay MCP server mode (`action-relay serve <App>`), the definitions are auto-prepended — no `#include` needed; just call the actions.

## Passing input

Scripts can be reused by accepting input via the CLI:

```bash
action-relay run script.cherri --input "hello"
action-relay run script.cherri --input-file ~/photo.jpg
action-relay run script.cherri --input-file a.pdf --input-file b.pdf
echo "from stdin" | action-relay run script.cherri --input-stdin
```

Inside the script, the input is the `ShortcutInput` global. Mapping rules and edge cases are in `references/execution.md`.

## References — read these as needed

Don't memorise these — load them on demand. Each is scoped tightly so you only pay for what you use.

| File | When to read |
|---|---|
| `references/language.md` | Anything beyond the cheat sheet: types, operators, advanced control flow, function syntax, menus, definitions, includes. Read this **first** when starting a non-trivial script. |
| `references/stdlib-index.md` | "Which action does X?" Fast lookup table covering every stdlib action with one-line descriptions and a pointer to the detailed file. |
| `references/stdlib-core.md` | Detailed signatures for **text, math, basic, scripting, builtin** actions. Used in nearly every script. |
| `references/stdlib-data.md` | **Documents, PDF, images, photos, media, web, network** actions. Read when handling files, HTTP, or media. |
| `references/stdlib-system.md` | **Device, settings, location, contacts, calendar, macOS-only, sharing, shortcuts, music, intelligence, translation, a11y, crypto.** |
| `references/raw-actions.md` | Custom action definitions, raw actions, importing from `.shortcut` files, parameter type system used in `action 'identifier' name(...)` syntax. **Required reading** when writing or interpreting a generated app-actions file. |
| `references/execution.md` | Full reference for `action-relay run` flags, the input mapping rules, and how to read compile/execution errors. |
| `references/pitfalls.md` | Known gotchas. Check here when something compiles but misbehaves, or when an error is opaque. |

## Output discipline

When you finish a Cherri-related task:

- Show the user the script you wrote (or the diff).
- Tell them exactly which `action-relay run` invocation to use.
- If you ran it yourself, show the relevant output, not the raw runner noise.
- If you hit a pitfall during the loop, mention which one — that's how `pitfalls.md` grows.

## What this skill does NOT cover

- Building or installing `action-relay` itself.
- Discovering App Intents (`action-relay serve`, MCP setup, intent metadata format).
- Anything about WorkflowKit XPC, code-signing, or the underlying Apple frameworks.

Those belong to other skills in this plugin (to be added). Stay focused on writing and executing Cherri.
