# Cherri + action-relay: Pitfalls

A growing list of gotchas hit during real use. Check here when something compiles but behaves wrong, or when an error message is opaque.

## Compilation

### `--skip-sign` is mandatory (handled internally)

`action-relay run` always invokes `cherri --skip-sign`. The default Cherri output is an AEA-encrypted container (`AEA1...` magic bytes) that `WFWorkflowDataRunDescriptor.initWithWorkflowData:` silently rejects. You don't need to worry about this when using `action-relay run`, but if you ever invoke `cherri` directly for debugging, remember to pass `--skip-sign`.

### String interpolation uses `{var}`, not `${var}` or `{{var}}`

```cherri
@name = "Claude"
show("Hello, {name}!")     // correct
show("Hello, ${name}!")    // literal $ — wrong
```

### Comments are `//` and `/* */`, not `#`

`#` is reserved for `#include` and `#define`. Using it as a comment is a syntax error.

### Variable references in expressions need the `@` prefix

```cherri
@i = 0
@i += 1
if @i > 3 { show("ok") }   // correct
if  i > 3 { show("ok") }   // deprecation warning, may break in future
```

Cherri currently emits a "Deprecated: Prefix variable reference with @" warning when you forget. Treat it as an error.

### Variables declared inside a block don't always escape

If you declare `@x` inside an `if` body and try to use it after the block, Cherri may not see it. Declare at the top scope you'll need it.

## Execution

### Required intent parameters with no default crash with `LNContextErrorDomain code: 2002`

When using app-specific actions (from `action-relay generate`), if the underlying App Intent has a required parameter with no default and you omit it, the runner crashes with code 2002. Always supply every non-optional argument. Optional parameters in generated definitions are prefixed with `?`.

### The implicit return is the last action's output

If your last action is a control-flow statement or a variable assignment, the output may be empty. End with an explicit value-producing action (e.g. `show("{result}")`) to make the output deterministic.

### `ShortcutInput` is `nil` when nothing was passed

```cherri
@x = ShortcutInput  // nil if --input/--input-file/--input-stdin not given
```

Guard with a "has any value" check before using it (note: bare `if @x` tests for has-value, `if !@x` tests for no-value):

```cherri
@x = ShortcutInput
if !@x {
    @x = "default value"
}
```

### Mixed text + file input becomes a heterogeneous NSArray

If you pass `--input "foo" --input-file bar.jpg`, `ShortcutInput` is an `NSArray` with `[NSString, NSURL]`. Most actions expect a single typed input — iterate or pull a specific element rather than passing the array as-is.

## Action discovery

### Stdlib actions vs app actions

Cherri ships ~300 built-in actions (see `stdlib-index.md`). For anything beyond that — e.g., creating a Note, sending a message, controlling a VM — you need a custom action definition. Generate one with `action-relay generate <App>` and `#include` it.

### Don't redefine actions Cherri already has

If you `#include` a generated definitions file that contains an action with the same name as a built-in, the build will fail. Rename the custom action in the generated file.

### Action identifiers from `extract.actionsdata` are stable per-app

When writing custom action definitions by hand, the identifier comes from the app's `Metadata.appintents/extract.actionsdata`. Use `action-relay generate` rather than guessing.

## Debugging workflow

1. Always run with `--compile-only` first. If syntax is broken, the runner will give worse error messages than the compiler.
2. Comment out actions by prefixing the line with `#` until the script compiles, then add them back one at a time.
3. To inspect the compiled output, run with `--compile-only --output /tmp/x.shortcut`. The result is an XML plist you can open in any editor.
4. To see what an app actually exposes, run `action-relay generate <App>` and read the resulting `.cherri` file — it's the source of truth for available actions and their parameter shapes.
