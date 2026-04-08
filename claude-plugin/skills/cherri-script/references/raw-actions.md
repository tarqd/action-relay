# Cherri Raw Actions & Custom Action Definitions

When Cherri's stdlib doesn't have the action you need, there are three escape hatches for reaching any Shortcut or App Intent action:

1. **Raw actions** (`rawAction`) — one-shot, emit a shortcut action by its `WFWorkflowActionIdentifier`.
2. **Custom action definitions** (`action 'id' name(...)`) — declare a reusable typed wrapper for any action.
3. **Importing actions** (`#import '<bundle-id>'`) — pull action definitions from the local Shortcuts toolkit database on macOS.

For `action-relay`, the main pattern is (2): run `action-relay generate <AppName>` to emit a `.cherri` file full of `action '<bundle-id>.<IntentName>' ...` definitions that wrap App Intents, then call them like normal Cherri functions.

## Raw actions — direct shortcut action emission

`rawAction` takes a string action identifier and an optional dictionary of `WFWorkflowActionParameters`. It emits exactly one Shortcut action inline, with no type checking or reuse.

```cherri
rawAction("is.workflow.actions.alert", {
    "WFAlertActionMessage": "Hello, world!",
    "WFAlertActionCancelButtonShown": false
})
```

The parameter dictionary keys are the raw Shortcut parameter keys (`WFAlertActionMessage`, `WFInput`, etc.), not Cherri argument names.

### Passing a variable into a raw action

For parameters that only accept a variable reference (not a string), prepend the inline `{var}` reference with `$`:

```cherri
@file = nil
rawAction("is.workflow.actions.documentpicker.save", {
    "WFInput": "${file}"
})
```

Only a single variable is permitted in a `$`-prefixed value. If the compiler doesn't detect exactly one variable, it treats the value as a plain interpolated string.

### When to use `rawAction`

- Quick one-off for an action you'll call exactly once.
- Prototyping before promoting to a reusable `action` definition.
- Actions the compiler has no metadata about and that you don't want to define formally.

For anything you'll call more than once, **prefer an action definition** — it gives you type checking, argument names, default values, and a normal-looking call site.

## Custom action definitions — `action 'identifier' name(...)` syntax

An `action` definition declares a reusable, typed wrapper for a Shortcut action. It looks and behaves like a function when called, but each call expands to a single native Shortcut action rather than a separate Cherri function body.

### Minimal form

```cherri
action 'com.example.app.MyAction' myCustomAction()

myCustomAction()
```

`action` is followed by:

1. A raw-string `WFWorkflowActionIdentifier` (single quotes).
2. The Cherri-side name you'll call it by.
3. A parenthesized argument list (may be empty).
4. An optional `: outputType`.
5. An optional trailing `{ "extraKey": value }` dictionary of fixed parameters.

### The `is.workflow.actions` shortcut

If the identifier has fewer than 4 namespace components, Cherri assumes it's a classic Shortcuts action and prepends `is.workflow.actions.`:

```cherri
action 'alert' showAlert(text message: 'WFAlertActionMessage')
// identifier becomes is.workflow.actions.alert
```

App Intent identifiers are always fully qualified (e.g. `com.apple.notes.CreateNoteIntent`) so this sugar doesn't apply to them.

### Arguments — binding Cherri args to parameter keys

Each argument's syntax is almost identical to a function argument, with one addition: a `: 'parameterKey'` suffix naming the `WFWorkflowActionParameters` key that the argument's value populates.

```
<type> [?]<name>: '<parameterKey>' [= <default>]
```

Example: the Show Alert action.

```cherri
action 'alert' showAlert(
    text message: 'WFAlertActionMessage',
    text ?title: 'WFAlertActionTitle',
    bool ?cancelButton: 'WFAlertActionCancelButtonShown' = true
)

showAlert("Hello, Cherri!")
showAlert("Hello, Cherri!", "Alert")
showAlert("Hello, Cherri!", "Alert", false)
```

Call arguments are positional and are type-checked against the declared types.

### Output types

Append `: <type>` after the argument list to declare the action's output type:

```cherri
action 'com.example.app.action' myCustomAction(variable file: 'WFInput'): bool
```

The output type lets you assign the call result to a typed variable without coercion warnings.

### Extra fixed parameters

To merge in extra `WFWorkflowActionParameters` that shouldn't be exposed as arguments, add a dictionary after the definition (and after any output type). These are emitted on every call:

```cherri
action 'com.example.app.action' myCustomAction(variable file: 'WFInput'): bool {
    "WFActionParameterName": true
}
```

This is the `rawAction` parameter dictionary, applied to every invocation of `myCustomAction`.

### Attributes

Optional attributes go between `action` and the identifier:

- `default` — when multiple definitions share the same identifier, decompilation picks this one.
- `mac` — macOS-only action. `!mac` — iOS/iPadOS only.
- `v<N>`, `v<N>>`, `v<N><` — iOS version restriction (minimum by default; `>` min, `<` max). You may use up to two.

```cherri
action default mac v15> 'com.example.MyAction' myAction()
```

### `#builtin` marker

When the compiler prints an action definition marked `#builtin`, it means the action is implemented with compile-time processing in the Cherri compiler itself and cannot be expressed as a plain user-level `action` definition.

## Importing actions from .shortcut files

On macOS, Shortcuts maintains a local toolkit database of every action installed on the device (including those contributed by third-party apps). `#import` pulls action definitions from that database by bundle identifier or app name:

```cherri
#import 'com.sindresorhus.Color-Picker'
// or
#import 'Color Picker'
```

To import the full set of standard Shortcuts actions:

```cherri
#import 'is.workflow.actions'
```

In practice you should **not** `#import 'is.workflow.actions'` — Cherri's stdlib already re-exposes most of them with cleaner, split-up signatures. Use `#import` for third-party app actions that aren't covered elsewhere.

### Searching imported actions

Once imported, list the actions and their types with the `--action=` CLI flag:

```bash
cherri file.cherri --action=appname
```

Search individual action names to see their enumeration values and parameter types.

### Localization

Use `--toolkit-locale=<locale>` to set the toolkit language. On non-macOS systems you can point the compiler at an extracted Shortcuts DB with `--toolkit=<path>`.

### `#import` vs `action-relay generate`

For App Intents specifically, `action-relay generate <AppName>` produces an equivalent `.cherri` file of `action` definitions directly from the app's `extract.actionsdata` metadata. In MCP mode (`action-relay serve <AppName>`), these generated definitions are automatically prepended to every `run_cherri_script` invocation — no `#import` or `#include` needed.

### Import questions (setup questions)

Separately from action imports, `#question` defines a setup prompt shown when the shortcut is first imported by a user:

```cherri
#question name "Enter Your Name" "Siri"

alert(name, "Hello")
```

A question may only be referenced once, inside an action argument — it cannot be used as an inline variable or reassigned. To capture a question into a variable, bind it to a `text()` action:

```cherri
#question store "Question" "Default"

const captured = text(store)
```

## Parameter types in action signatures

These are the types you'll see on the left-hand side of arguments in `action ... (...)` definitions. They're the same types used for function arguments, plus the `variable` and content-item types that are specific to action interop.

### Basic value types

| Cherri type | Accepts | Notes |
|-------------|---------|-------|
| `text` | string literals, interpolated strings, text variables | Most common. Used for strings, dates-as-text, URLs. |
| `number` | integer literals, numeric variables | Integer-valued. |
| `float` | float literals, float variables | Use for doubles/measurements. |
| `bool` | `true` / `false` / bool variables | Compiles to `1`/`0`. |
| `dictionary` | JSON object literal or dict variable | Use for structured parameters. |
| `array` | JSON array literal or array variable | Use for list parameters. |
| `variable` / `var` | any variable reference | Passes the value through as a variable reference with no type coercion. Use for parameters that must receive a variable, not a literal. |

### Optional arguments: `?` prefix

Prefix the argument **name** with `?` to mark it optional. Optional arguments may be omitted or passed as `nil`; required ones must be supplied or the compiler errors.

```cherri
action 'com.apple.notes.CreateNoteIntent' createNote(
    text title: 'title',
    text ?body: 'body',
    text ?folder: 'folder'
)

createNote("Groceries")                        // body and folder omitted
createNote("Groceries", "Milk, eggs")          // folder omitted
createNote("Groceries", "Milk, eggs", "Home")  // all supplied
createNote("Groceries", nil, "Home")           // skip body, set folder
```

Trailing optional arguments may simply be omitted. To skip an optional argument and set one after it, pass `nil`.

### Literal-only arguments: `!` suffix on the type

Append `!` to the type to require a literal value (no variable references allowed). Rare for action definitions; more common in function signatures.

```cherri
action 'com.example.MyAction' myAction(text! mode: 'WFMode')
```

### Default values

Append `= <value>` to the argument to supply a default. The compiler will warn when a call uses the default, since omitting the argument produces a smaller shortcut.

```cherri
action 'alert' showAlert(
    text message: 'WFAlertActionMessage',
    bool ?cancelButton: 'WFAlertActionCancelButtonShown' = true
)
```

Default value literal types must match the argument type: `text` takes `"..."`, `number` takes an integer, `float` takes a decimal, `bool` takes `true`/`false`.

### Enumerations — restricted string sets

Define an `enum` with a fixed set of raw string values, then use it as an argument type. The compiler enforces that call sites pass only listed values.

```cherri
enum Color {
    'Red',
    'Green',
    'Blue'
}

action 'com.example.app.SetColor' setColor(Color color: 'WFColor')

setColor("Red")     // ok
setColor("Purple")  // compile error
```

Multiple formats are accepted (one per line, one-liner, `{...}` on the same line or the next line).

#### Quantity enums — `#` prefix

Prefix an enum-typed argument with `#` to make the value a Shortcut quantity field (number + unit), using the enum values as the units:

```cherri
enum Durations {
    'sec',
    'min',
    'hr'
}

action 'com.example.app.Wait' wait(#durations: 'WFDuration' = qty(0, "sec"))
```

### Color type

Some actions take a `color` value built from RGBA floats:

```cherri
color foreground = color(1.0, 0.0, 0.0, 1.0)
```

Arguments accept it as:

```
color(float red = 0.0, float green = 0.0, float blue = 0.0, float alpha = 1.0)
```

### Content item types (files, photos, media, etc.)

Shortcut parameters that take typed content — files, images, media, contacts, URLs as content items, etc. — use Cherri's short-form content-item type names. The common ones:

| Cherri type | Shortcut content item | Use for |
|-------------|----------------------|---------|
| `file` | `WFGenericFileContentItem` | generic file input |
| `image` | `WFImageContentItem` | photo / image input |
| `media` | `WFAVAssetContentItem` | audio / video |
| `pdf` | `WFPDFContentItem` | PDF input |
| `richtext` | `WFRichTextContentItem` | rich text |
| `contact` | `WFContactContentItem` | contact |
| `location` | `WFLocationContentItem` | location |
| `date` | `WFDateContentItem` | date content item |
| `email` | `WFEmailAddressContentItem` | email address |
| `phonenumber` | `WFPhoneNumberContentItem` | phone number |
| `webpage` | `WFSafariWebPageContentItem` | Safari webpage |
| `article` | `WFArticleContentItem` | article |
| `folder` | `WFFolderContentItem` | folder |
| `app` | `WFAppStoreAppContentItem` | App Store app |
| `itunes` | `WFiTunesProductContentItem` | iTunes product |
| `maplink` | `WFDCMapsLinkContentItem` | Maps link |
| `text` | `WFStringContentItem` | text content item |

These types are used for both coercion and action argument types. In practice, action-relay's generator maps most App Intent file/photo/media parameters to `variable` (so you can pass through a `ShortcutInput` or a `selectFile()` result) — see below.

### `variable` — the pass-through type

`variable` means "accept any variable reference, don't coerce it". This is how you wire the output of one action into the input of another without the compiler trying to turn it into a text literal:

```cherri
action 'com.apple.notes.AddFileAttachmentLinkAction' addFileAttachment(
    variable file: 'file',
    variable note: 'targetNote'
)

@photo = ShortcutInput
addFileAttachment(photo, someNote)
```

Generated action-relay definitions use `variable` for:

- App Intent `IntentFile` parameters (files, images, media) — header comment reads `// file, image, or media variable`
- Entity-typed parameters — header comment reads `// entity ID for <TypeName>`
- Unknown/unmapped parameter types

### Reading an action-relay generated definition file

`action-relay generate <App>` emits files that look like this:

```cherri
// Auto-generated Cherri action definitions for Notes
// Bundle: com.apple.notes

// Create a new note
action 'com.apple.notes.CreateNoteIntent' createNote(
    text title: 'title',
    text ?body: 'body',
    text ?folder: 'folder'
)

// Add a file attachment to a note
//   - file: file, image, or media variable
//   - note: entity ID for NoteEntity
action 'com.apple.notes.AddFileAttachmentLinkAction' addFileAttachment(
    variable file: 'file',
    variable note: 'targetNote'
)

// Set the paragraph style
//   - style: one of: title, heading, subheading, body, monostyled, bulleted, dashed, numbered, checklist
action 'com.apple.notes.SetParagraphStyleLinkAction' setParagraphStyle(
    text style: 'style'
)
```

Things to notice when reading one:

- **Identifier** (the single-quoted string) is the full App Intent type name. Don't change it — that's what routes the call to the right intent.
- **Cherri name** (e.g. `createNote`) is a sanitized, lowerCamelCase version of the intent name with any trailing `Intent` stripped. Call sites use this.
- **Parameter key** (the single-quoted string after `:` in each argument) is the raw App Intent parameter name. Don't change it — that's the `WFWorkflowActionParameters` key.
- **Header comments** starting `//   - <arg>:` describe constraints that can't be expressed in the signature: enum allowed values, entity types, file/media variable expectations. Cherri does **not** allow inline comments inside an action definition's parentheses, so constraint hints are always above the `action` line.
- **`text` parameters that look like enums** really are enums in the underlying intent; pass only the listed strings from the `// one of:` comment.
- **`variable` parameters** expect a variable reference — typically `ShortcutInput`, a value returned by another action, or a file selected via `selectFile()`. Don't pass a literal.

Calling the generated actions from a script is then exactly like calling any other Cherri action:

```cherri
@title = "Meeting notes"
@body = "Discussed project timeline"
createNote(title, body, "Work")

setParagraphStyle("heading")
```

In MCP mode (`action-relay serve Notes`), the generated file is auto-prepended to every script, so you can call `createNote(...)` directly without any `#include`.
