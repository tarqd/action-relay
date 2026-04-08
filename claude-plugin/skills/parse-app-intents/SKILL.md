---
name: parse-app-intents
description: Use when investigating, debugging, or hand-extracting App Intent metadata from a macOS .app bundle — locating the extract.actionsdata JSON, decoding its schema, mapping value-type wrappers to concrete Swift/MCP types, listing intents and their parameters, finding mangled type names, or diagnosing why action-relay's auto-parser missed or mis-typed something. Triggered by phrases like "what intents does this app expose", "parse the actionsdata", "decode this value type", "find the mangled name", "why didn't action-relay pick up X", or any reverse-engineering of App Intent schemas.
---

# parse-app-intents

## When to use this skill

Use this skill when the task involves **reading App Intent metadata directly** rather than calling intents through the action-relay binary:

- The user wants to know what intents an app exposes, including hidden / non-discoverable ones.
- `action-relay` (CLI or MCP) failed to surface an intent, mis-typed a parameter, or fell through to `unknown(typeIdentifier:)`.
- The user is extending `Discovery.swift` or `SchemaGenerator.swift` and needs to understand the source-of-truth JSON shape.
- You need a mangled Swift type name for an intent (e.g. for dylib injection, runtime type resolution, or class-dump cross-referencing).
- You're surveying multiple apps to find which ones use a particular wrapper kind, parameter pattern, or system protocol.

If the task is "just call this intent" or "discover and run", use the action-relay binary directly — no skill needed.

## The file you're parsing

Every app that ships App Intents has a JSON file at:

```
<App>.app/Contents/Resources/Metadata.appintents/extract.actionsdata
```

Some apps put it under `<App>.app/Contents/Metadata.appintents/extract.actionsdata` instead — check both. Apps with intent extensions (e.g. Notes' WidgetExtension) have additional copies inside `Contents/PlugIns/*.appex/Contents/Resources/Metadata.appintents/`.

To locate metadata across the host:

```bash
find /Applications /System/Applications -name extract.actionsdata 2>/dev/null
```

The example app in this repo is the easiest case to study — only 2 actions, no enums, no entities:

```
example-app/ActionRelayExample.app/Contents/Resources/Metadata.appintents/extract.actionsdata
```

Open it before reading the references; it grounds everything that follows.

## Top-level shape

The file is a single JSON object. Across 33 surveyed installed apps, the distinct top-level keys are:

```
actions          assistantEntities    assistantIntentNegativePhrases
assistantIntents autoShortcutProviderMangledName    autoShortcuts
entities         enums                generator
negativePhrases  queries              shortcutTileColor    version
```

**You almost always care about `actions` and `enums`.** Everything else is for assistant integration, search registration, or compile metadata. Full breakdown in `references/schema.md`.

## The investigation loop

Follow this order — it's the fastest path from "I have an app" to "I understand its intent surface":

1. **Locate** the actionsdata. If absent, the app has no App Intents and there's nothing to parse.
2. **Skim top-level shape** with `jq 'keys' file` and `jq '.actions | length' file`. This tells you whether you're looking at an empty stub or a real surface.
3. **List action identifiers** with `jq '.actions | keys' file`. If the user named a specific intent, grep for it here first.
4. **For each action of interest**, dump its parameters: `jq '.actions["<id>"].parameters' file`. Each parameter has a `name`, `valueType`, `isOptional`, and may have `typeSpecificMetadata` for a default. See `references/schema.md` for the parameter object shape.
5. **Decode each parameter's `valueType`** using the wrapper-kind table in `references/value-types.md`. Watch for `intents` and `searchCriteria` wrappers — `action-relay`'s parser does NOT handle these (see `references/parser-notes.md`).
6. **If you need the runtime type name** (for dylib injection, etc.), grab `mangledTypeName` and `fullyQualifiedTypeName` from the action object.

For batch surveys ("which apps use X?"), use the recipes in `references/recipes.md` rather than rolling your own.

## Quick anatomy

A minimal action object looks like this (abbreviated from the example app's `GreetIntent`):

```json
{
  "GreetIntent": {
    "identifier": "GreetIntent",
    "title": { "key": "Greet" },
    "descriptionMetadata": { "descriptionText": { "key": "Returns a greeting" } },
    "fullyQualifiedTypeName": "ActionRelayExample.GreetIntent",
    "mangledTypeName": "18ActionRelayExample11GreetIntentV",
    "isDiscoverable": true,
    "openAppWhenRun": false,
    "parameters": [
      {
        "name": "name",
        "title": { "key": "Name" },
        "isOptional": false,
        "parameterDescription": { "key": "The person's name" },
        "valueType": { "primitive": { "wrapper": { "typeIdentifier": 0 } } },
        "typeSpecificMetadata": [
          "LNValueTypeSpecificMetadataKeyDefaultValue",
          { "string": { "wrapper": "World" } }
        ]
      }
    ],
    "outputType": { "primitive": { "wrapper": { "typeIdentifier": 0 } } }
  }
}
```

The four most important things to recognize on sight:

- **`valueType` is always wrapped twice**: an outer kind (`primitive`/`linkEnumeration`/`entity`/`array`/`measurement`/`intents`/`searchCriteria`) and an inner `wrapper` object. Older metadata sometimes omits the inner `wrapper` layer for `linkEnumeration` and `entity` — `Discovery.swift` tolerates both.
- **Primitive types are integer-coded**: `0=string, 1=bool, 2=integer, 7=double, 8=date, 10=location, 11=url, 12=intentFile`. Full table in `references/value-types.md`.
- **Defaults live in `typeSpecificMetadata`**, not `defaultValue`. The encoding is `["LNValueTypeSpecificMetadataKeyDefaultValue", {<typeKey>: {"wrapper": <value>}}]`. Bool defaults are encoded as `int` (0=false, 1=true).
- **String values are usually buried under `.key`**: `title.key`, `parameterDescription.key`, `descriptionMetadata.descriptionText.key`. The siblings are localization metadata.

## References — read these as needed

| File | When to read |
|---|---|
| `references/schema.md` | Full JSON shape: every top-level key, the action object, the parameter object, enum encoding, default-value encoding, entity / query schemas. **Read first** when going beyond the cheat sheet above. |
| `references/value-types.md` | Primitive type ID table, wrapper-kind table, mangled-type-name conventions, what each `typeIdentifier` means and where it's used in the wild. |
| `references/recipes.md` | Working `jq` and `python3` snippets for common queries — list actions, dump params, find optional/required, hunt for unhandled wrappers, scan multiple apps. **Use these instead of writing your own** unless you have a good reason. |
| `references/parser-notes.md` | Where `Sources/action-relay/Discovery.swift` succeeds, where it falls through to `.unknown`, and which wrapper kinds it currently ignores. Read before extending the parser or before reporting "action-relay is broken". |

## Output discipline

When you finish a parse-app-intents task:

- Tell the user where you read the data from (full path).
- Summarise what you found in plain English first ("Notes exposes 47 actions, 12 of which are discoverable; the `CreateNoteLinkAction` takes a folder, title, and body, where body is optional with no default.").
- Show raw JSON only when the user asks for it or when ambiguity demands it.
- If you hit an unknown wrapper kind or `typeIdentifier`, name it and add it to `references/parser-notes.md` so the gap doesn't get re-discovered.

## What this skill does NOT cover

- **Executing intents** — that's the action-relay run/serve flow.
- **Writing Cherri scripts** that call discovered intents — see the `cherri-script` skill.
- **Reverse-engineering the binary representation** of compiled `.shortcut` files (that's a different artifact, see `research/analysis/`).
- **Code-signing, entitlements, or XPC details** — separate concern.
