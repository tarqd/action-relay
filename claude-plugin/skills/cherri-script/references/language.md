# Cherri Language Reference

## Source files & comments

Cherri source files use the `.cherri` extension. Comments use C-style syntax (NOT `#`, which is reserved for preprocessor directives like `#include` and `#define`).

```cherri
// Single-line comment

/*
  Multi-line comment
  spans several lines
*/
```

Comments are stripped from the compiled Shortcut by default. To include them as visible Comment actions, use `cherri file.cherri --comments` (`-c`), or emit explicitly with:

```cherri
comment('This always ends up in the Shortcut as a Comment action.')
comment('
Multiline explicit comment.
')
```

## Types & literals

### Text

```cherri
@s = "hello"
@interp = "Name: {s}\n"           // supports interpolation + escapes
@multi  = "line1
line2
line3"                             // literal multiline allowed
```

Escapes: `\"`, `\n`, `\t`, `\\`. Interpolation uses `{var}` (NOT `${var}` or `{{var}}`).

### Raw text

```cherri
@raw = 'no {interpolation} here, i\'m literal'
```

Raw text disables interpolation (except `\'`) and compiles faster. Not allowed inside dictionary/array literals (those must be valid JSON).

### Number / Float / Bool

```cherri
@n     = 42
@pi    = 3.14
@flag  = true      // compiles to 1
@off   = false     // compiles to 0
```

### Dictionary

```cherri
@empty1: dictionary
@empty2 = {}

@text = "world"
@dict = {
    "k1": "hello {text}",
    "k2": 5,
    "k3": true,
    "k4": ["a", "b", "c"]
}

// Static key access (raw string only, no var refs)
@v = dict['k1']

// Dynamic key access (variable key allowed)
#include 'actions/scripting'
getValue(dict, "k1")
```

### Array

```cherri
@empty1: array
@empty2 = []

@arr = [5, "test", {"k": 1}, "{someVar}"]

@arr += "appended"   // append only; cannot remove items
```

Contents must be valid JSON. To "remove" items, iterate into a new array.

### Nil / empty

```cherri
@empty          // declared without value
@nilVar = nil   // explicit empty

setMetadata(nil, nil, "Title")   // nil skips optional args
```

`nil` compiles faster than `""`, `[]`, `{}`.

### Type declarations (no initial value)

```cherri
@t: text
@n: number
@f: float
@b: bool
@a: array
@d: dictionary
@r: variable      // pure variable reference
```

Declaring the type up front is faster than inferring from empty literals and lets you append into typed storage:

```cherri
@builder: text
for item in list {
    @builder += "{item}"
}
show(builder)
```

### Type coercion

```cherri
@s    = "5"
@n    = s.number            // coerce via .type suffix
@inl  = "Number: {s.number}"
@txt  = "{anyVar}"          // coerce to text via interpolation
@txt2 = text(anyVar)        // explicit coercion action
```

Coercions available: `.text`, `.number`, `.dictionary`, plus content-item types (`app`, `article`, `contact`, `date`, `email`, `file`, `folder`, `image`, `location`, `media`, `pdf`, `phonenumber`, `richtext`, `webpage`, etc.).

### Enum

```cherri
enum Color {
    'Red',
    'Green',
    'Blue'
}
```

Enums take raw string values, comma-separated. Used as argument types in function / action definitions.

### Color

```cherri
color bg = color(1.0, 0.0, 0.0, 1.0)   // r, g, b, a as floats 0.0-1.0
```

## Variables, constants & globals

### Variables (`@`)

```cherri
@name = "World"        // compiles to Set Variable + Text action
@name += " again"      // append (text)
```

Identifiers may include letters, digits, underscores, and Unicode letters.

### Constants (prefer these)

```cherri
const x = 5
alert("{x}")
```

`const` represents Shortcuts "Magic Variables" — a direct reference to an action's output. Smaller + faster than `@`. Cannot be reassigned or appended to. Arrays and bare variable references cannot be `const` (they require mutation).

### Number modifiers

```cherri
@i = 0
@i += 1   // increment
@i -= 1   // decrement
@i *= 2   // multiply
@i /= 2   // divide
```

### Globals (case-sensitive)

```cherri
@input  = ShortcutInput
@now    = CurrentDate
@clip   = Clipboard
@device = Device
@inline = "Got: {ShortcutInput}"
```

### Ask Each Time

The `Ask` global prompts the user. It cannot be assigned to a variable — only used as an action argument or inlined in a string.

```cherri
wait(Ask)
wait(Ask: 'How many seconds?')
@prompt = "My name is {Ask}"
```

### The `@` prefix rule for variable references

Use `@name` **only when assigning or declaring** a variable. When *referencing* an existing variable inside an expression, condition, action call, or interpolation, use the bare identifier (no `@`).

```cherri
@count = 5             // assignment: @
@count += 1            // compound assignment: @
if count > 3 { }       // reference: no @
alert("{count}")       // interpolation: no @
@double = count * 2    // RHS reference: no @
```

## Expressions & operators

Arithmetic: `+` `-` `*` `/` `%`. An expression with exactly two operands compiles to a single Math action; more complex expressions chain multiple Math actions.

```cherri
@a = 54 + 6              // one Math action
@b = 54 * a + (6 * 7)    // multiple Math actions
```

### String interpolation & key access

```cherri
@d = {"Name": "Ada"}
@s = "Hi {d['Name']}"            // get key inline
@n = "Count: {d['Name'].number}" // get key + coerce inline
```

## Control flow

### If / else

```cherri
@x = 5
if x > 6 {
    // ...
} else {
    // ...
}
```

The first operand must be a variable (reference, not an `@` declaration). The second operand may be a literal or variable.

**Conditional operators:**

| Operator     | Meaning                 |
|--------------|-------------------------|
| `==`         | Is                      |
| `!=`         | Is Not                  |
| `>` `>=`     | Greater (or equal)      |
| `<` `<=`     | Less (or equal)         |
| `contains`   | Contains                |
| `!contains`  | Does not contain        |
| `beginsWith` | Begins with             |
| `endsWith`   | Ends with               |
| `<>`         | Between (two operands)  |

**Between (`<>`)** takes two space-separated operands:

```cherri
if x <> 5 7 {    // true if 5 <= x <= 7
    // ...
}
```

**Has value / no value** — bare variable, optionally negated:

```cherri
if variable  { /* has any value */ }
if !variable { /* is empty */ }
```

### Logical combinators

Only one operator per chain — Shortcuts supports "All" (`&&`) OR "Any" (`||`), not mixed.

```cherri
if a == "test" && b == 1 { }
if a == "test" || b == 1 { }
```

### Repeat N times

```cherri
@items: array
repeat i for 6 {
    @items += "Item {i}"
}
```

The count may be a variable. `i` becomes a local index variable (prefer it over the `RepeatIndex` global when nesting).

### Repeat with each (for-in)

```cherri
@list = list("a", "b", "c")
for item in list {
    alert(item)
}
```

`list` must be an iterable variable. Use the named loop variable (`item`) instead of the `RepeatItem` global.

### Nesting

`if`, `repeat`, `for`, and `menu` may all be arbitrarily nested. A `nothing()` action is auto-appended to the end of each block to discard the block's output and save memory.

### Control-flow expressions (capture output)

Prefix an `if` / `menu` / `repeat` / `for` with `const NAME =` to capture its result:

```cherri
#include 'actions/network'
@model = "{Device['Model']}"
const conn = if model == "iPhone" {
    getCellularDetail("Carrier Name")
} else {
    getWifiDetail("Network Name")
}
show("{conn}")
```

`repeat` / `for` accumulate returned values into an array:

```cherri
const mapped = for item in items {
    number(item)
}
```

## Functions

Functions are injected at the top of the Shortcut and executed via a Run Shortcut self-call. They reduce code duplication but add overhead — for simple reuse, prefer `copy`/`paste` pastables.

### Basic definition

```cherri
#include 'actions/scripting'

function add(number op1, number op2): number {
    const result = op1 + op2
    output("{result}")
}

const sum = add(2, 3)
show("{sum}")
```

- Arguments are typed; pass any type from the [types](#types--literals) section.
- `output(value)` returns a value. If omitted, the function returns nothing.
- The `: number` return type is optional; if present, misuse is caught at compile time.

### Argument modifiers

```cherri
function f(text ?optional) { }              // ? before name = optional
function f(text! literalOnly) { }           // ! after type = must be a literal
function f(text msg = "Hello, World!") { }  // default value
```

### Recursion

Functions may call other functions and themselves. Guard your base case:

```cherri
function fibonacci(number n): number {
    if n <= 1 {
        output("{n}")
    } else {
        const a = n - 1
        const b = n - 2
        const f1 = fibonacci(a)
        const f2 = fibonacci(b)
        const sum = f1 + f2
        output("{sum}")
    }
}

const r = fibonacci(7)
show("{r}")   // 13
```

## Menus

### Choose from menu (switch-like, user selects)

```cherri
menu "Prompt text" {
    item "Item 1":
        alert("picked 1")
    item "Item 2":
        alert("picked 2")
}
```

Prompt and item labels may be literals or variables. Capture the selected branch's output with `const result = menu "..." { ... }`.

### Choose from list

```cherri
#include 'actions/scripting'

@items  = list("Item 1", "Item 2", "Item 3")
@chosen = chooseFromList(items, "Choose one")
```

List items must be text (interpolation allowed).

## Pastables (copy / paste)

Pre-processor macros: paste verbatim Cherri code at use sites. Cheaper than functions for inline reuse (no Run Shortcut overhead). `paste` must appear *after* its `copy`.

```cherri
copy greet {
    alert("Hello!")
}

paste greet
alert("Middle")
paste greet
```

## Custom action definitions

Declare a Cherri-level wrapper around a raw Shortcuts action identifier. Full parameter-syntax details (encoding, coercions, keys) live in `raw-actions.md`; core shape:

```cherri
action 'com.example.app.SomeAction' myCustomAction(
    text title,
    text ?subtitle,
    number count = 0,
    Color color
)

myCustomAction("Hi", nil, 5, "Red")
```

Enum parameters use a declared `enum`; prefix the type with `#` to mark it as a quantity unit:

```cherri
enum Durations { 'sec', 'min', 'hr' }

action 'com.example.app.Wait' myWait(#durations: 'WFDuration' = qty(0, "sec"))
```

## `#include` directives

Two flavors, distinguished by quote style:

```cherri
#include 'actions/scripting'      // STDLIB: single quotes, bare category path
#include 'actions/network'
#include 'actions/device'
#include 'stdlib'                 // everything

#include "helpers/notes.cherri"   // FILE: path to another .cherri file
```

Rules:
- A given file can be included at most once across the whole include chain.
- Includes are resolved before parsing; the included content is inlined.
- Relative paths are rooted in the including file's directory unless they contain `..`.
- You may `#include` anywhere in the file, not just at the top.

## `#define` metadata

Set compile-time Shortcut metadata. All `#define` directives are optional.

### Icon

```cherri
#define color purple
#define glyph smileyFace
```

Colors: `red`, `darkorange`, `orange`, `yellow`, `green`, `teal`, `lightblue`, `blue`, `darkblue`, `violet`, `purple`, `pink`, `taupe`, `gray`, `darkgray`.
Glyph identifiers: see https://glyphs.cherrilang.org/.

### Shortcut name (overrides filename)

```cherri
#define name My Shortcut
```

### Input / output content types

```cherri
#define inputs  image, text
#define outputs app, file
```

Defaults: inputs = all, outputs = none. Values are content-item type names (`text`, `image`, `file`, `pdf`, `url`, `contact`, ...).

### Response to no input

```cherri
#define noinput stopwith "Nothing to do"
#define noinput getclipboard
#define noinput askfor text
```

### Where the Shortcut appears (`from`)

```cherri
#define from menubar, sleepmode, onscreen
```

Values: `menubar`, `quickactions`, `sharesheet`, `notifications`, `sleepmode`, `watch`, `onscreen`, `search`, `spotlight`.

### Quick Action targets (requires `from quickactions`)

```cherri
#define from quickactions
#define quickactions finder, services
```

### Platform lock

```cherri
#define mac true     // or false for iOS-only
```

Errors if you use an action unavailable on the targeted platform.

### Minimum iOS version

```cherri
#define version 18.4
```

Warns if you use actions newer than the targeted version.

## Gotchas

- `#` is preprocessor only — use `//` or `/* */` for comments.
- Interpolation is `{var}`, not `${var}` or `{{var}}`.
- String interpolation dereferences variables with no leading `@`; `"{@foo}"` is wrong.
- `@` goes on the LHS of assignments and declarations ONLY. Drop it everywhere else.
- `const` outputs are Magic Variables — can't be reassigned or appended; not valid for arrays or variable refs.
- Array items can never be removed — iterate into a new array if you need a filtered list.
- Raw single-quoted strings are NOT allowed inside dictionary/array literals (JSON requires double quotes).
- `if` must start with a variable reference as the first operand; literals only allowed on the right.
- Logical `&&` and `||` cannot be mixed in one condition chain (Shortcuts limitation).
- Functions inject abstraction machinery at the top of the Shortcut — for tiny reuse prefer `copy`/`paste`.
- Required intent parameters with no default will cause runtime errors (`LNContextErrorDomain 2002`) if omitted.
- Prefer `nil` over `""`/`[]`/`{}` when you want an empty optional — it's faster to compile.
- Type-declaring variables (`@x: text`) compiles faster than letting the type be inferred from an empty literal.
