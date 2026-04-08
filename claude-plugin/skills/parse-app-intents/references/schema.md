# extract.actionsdata Schema

The `extract.actionsdata` file is a JSON document emitted by the Swift compiler at app build time. It describes every App Intent, entity, query, and enum the app exposes. This file is the canonical source for everything you can do programmatically — there is no separate registration manifest.

This reference documents every shape you'll encounter in the wild, based on a survey of 33 installed apps. Concrete byte-for-byte examples are pulled from real apps and labelled with their source.

---

## Top-level keys

Distinct top-level keys observed across all 33 surveyed apps:

| Key | Type | Purpose |
|---|---|---|
| `version` | int | Schema version emitted by the Swift compiler. Increment indicates a breaking change in the format. |
| `generator` | string/object | Compiler tool that produced the file. Diagnostic only. |
| `actions` | object (id → action) | **The main payload.** Map of intent identifier → action object. See "Action object" below. |
| `enums` | array OR object | App-defined `AppEnum` types referenced by parameters. Two encodings — see "Enum object" below. |
| `entities` | array OR object | App-defined `AppEntity` types (e.g. a Note, a Folder). Referenced by parameters via `entity.wrapper.typeName`. |
| `queries` | array OR object | `EntityQuery` definitions — how the system finds entities matching user input. |
| `assistantIntents` | array | Subset of intents registered for Apple Intelligence / Siri assistant use. |
| `assistantEntities` | array | Entities surfaced to the assistant. |
| `assistantIntentNegativePhrases` / `negativePhrases` | array | Phrases the assistant should NOT match against. |
| `autoShortcuts` | array | App-provided default shortcuts (`AppShortcutsProvider`). |
| `autoShortcutProviderMangledName` | string | Mangled Swift type name of the provider class. |
| `shortcutTileColor` | int/object | UI tint for the Shortcuts app tile. |

**You almost always care about `actions` and `enums`.** Everything else is for assistant integration, search registration, or compile metadata.

---

## Action object

Every entry in the `actions` dict has these keys (observed across all surveyed apps; some are optional):

| Key | Type | Notes |
|---|---|---|
| `identifier` | string | Stable identifier — also the dictionary key. Use this when constructing workflow plists. |
| `title` | object | Localized display name. Real value is at `.title.key`. |
| `descriptionMetadata` | object | Wraps `descriptionText.key` (the human-readable description) and `searchKeywords`. |
| `parameters` | array | Each entry is a Parameter object — see below. May be empty. |
| `outputType` | object | A `valueType` describing the action's return value. May be `null` for actions that return nothing. |
| `mangledTypeName` / `mangledTypeNameV2` | string | The Swift mangled type name for the intent struct (e.g. `18ActionRelayExample11GreetIntentV`). Used for runtime type resolution via `_typeByName`. |
| `mangledTypeNameByBundleIdentifier` / `…V2` | object | Per-bundle alternate names for intents shared across multiple bundles. Usually empty. |
| `fullyQualifiedTypeName` | string | The Swift module-qualified name (e.g. `ActionRelayExample.GreetIntent`). |
| `isDiscoverable` | bool | Whether the intent should appear in Shortcuts/Spotlight. **Action-relay filters by this.** |
| `openAppWhenRun` | bool | Whether running the intent should foreground the app. |
| `authenticationPolicy` | int | 0 = none. Higher values mean device unlock / biometric required. |
| `isAuthPolExplicit` | bool | Whether the policy was set explicitly vs inherited. |
| `availabilityAnnotations` | object | Per-platform `@available` annotations from the source. Usually `LNPlatformNameWildcard.introducedVersion = "*"`. |
| `effectiveBundleIdentifiers` | array | Bundle IDs the intent ships under (for shared intent extensions). |
| `outputFlags` | int | Bitfield. Most actions have 0. |
| `presentationStyle` | int | UI presentation hint (default `0`). |
| `requiredCapabilities` | int/object | Bitfield of required device capabilities. |
| `supportedModes` | int | Bitfield of supported execution modes. |
| `systemProtocolMetadata` / `…V2` | object | Apple system protocols this intent conforms to (e.g. `OpenIntent`). Empty for app-defined intents. |
| `systemProtocols` | array | List of system protocol identifiers. |
| `typeSpecificMetadata` | array | Alternating `[key, value, key, value, …]` metadata at the action level. Rare; usually only on parameters. |
| `visibilityMetadata` | object | Wraps `isDiscoverable` and other visibility hints. Action-relay reads `isDiscoverable` from here OR from the top-level `isDiscoverable`. |
| `assistantDefinedSchemas` / `assistantDefinedSchemaTraits` | array | Apple Intelligence-only metadata. |

### Localization wrappers

Almost every "human-readable string" in this file is wrapped in an object like:

```json
{
  "alternatives": [],
  "key": "The actual text"
}
```

`key` is the plain string. `alternatives` lists synonyms used for natural-language matching. Some strings additionally carry a `table` field (the .strings table the localization came from). Always reach for `.key` first.

---

## Parameter object

Each entry of `action.parameters` is an object:

| Key | Type | Notes |
|---|---|---|
| `name` | string | The Swift property name on the intent struct. **This is the key to use when constructing the workflow's `WFWorkflowActionParameters`.** |
| `title` | object | Localized display name. Read `.title.key`. |
| `parameterDescription` | object | Localized description. Read `.parameterDescription.key`. (Note: some apps put it in `descriptionMetadata.descriptionText.key` instead — Discovery.swift checks both.) |
| `valueType` | object | The parameter's static type. **Always wrapped twice — see "ValueType wrappers" below.** |
| `isOptional` | bool | Whether the parameter has `?` in Swift. |
| `isInput` | bool | Whether the parameter is the action's primary input (the value piped in from the previous Shortcut action). |
| `inputConnectionBehavior` | int | Hint for how the Shortcuts UI should link this parameter from the previous action's output. |
| `dynamicOptionsSupport` | int | Whether the parameter supports dynamic option providers. |
| `capabilities` | int | Bitfield of parameter capabilities (e.g. supports arrays, supports magic variables). |
| `resolvableInputTypes` | array | Other types the system can coerce into this parameter. **Action-relay ignores this** — it only reads `valueType`. |
| `typeSpecificMetadata` | array | Alternating `[key, value, …]` array of metadata entries — defaults, bounds, formatting hints, etc. See "Default values" below. |

There is no `defaultValue` field on the parameter object directly (despite Discovery.swift checking for one — that branch is dead code on every app surveyed). Defaults always live inside `typeSpecificMetadata`.

---

## ValueType wrappers

A `valueType` is **always** an object with exactly one key, indicating the wrapper kind. The value is itself an object containing a `wrapper` key. (Older metadata sometimes omits the `wrapper` layer for `linkEnumeration` and `entity`; Discovery.swift tolerates both.)

The seven wrapper kinds observed across all surveyed apps are: `primitive`, `linkEnumeration`, `entity`, `array`, `measurement`, `intents`, `searchCriteria`.

### `primitive`

```json
{ "primitive": { "wrapper": { "typeIdentifier": 0 } } }
```

`typeIdentifier` is an integer encoding the primitive type. Full table in `value-types.md`. The eight values seen in the wild: `0=string, 1=bool, 2=integer, 7=double, 8=date, 10=location, 11=url, 12=intentFile`.

### `linkEnumeration`

```json
{ "linkEnumeration": { "wrapper": { "identifier": "AttachmentType" } } }
```

`identifier` is the key into the top-level `enums` map. Look up the cases there to enumerate allowed values.

### `entity`

```json
{ "entity": { "wrapper": { "typeName": "GroupEntity" } } }
```

`typeName` is the key into the top-level `entities` map. The runtime resolves these via `EntityQuery` — at the protocol level you pass an opaque entity ID string.

### `array`

```json
{
  "array": {
    "wrapper": {
      "capabilities": 3,
      "memberValueType": {
        "primitive": { "wrapper": { "typeIdentifier": 0 } }
      }
    }
  }
}
```

`memberValueType` is itself a fully-formed `valueType` — recurse to decode it. `capabilities` is a bitfield about how the array can be constructed from upstream data.

### `measurement`

```json
{ "measurement": { "wrapper": { "unitType": 7 } } }
```

`unitType` is an integer encoding the measurement dimension (e.g. `Measurement<UnitDuration>`). Action-relay surfaces this as `number` with a description, but the actual unit is opaque.

### `intents` *(parser gap — see parser-notes.md)*

```json
{ "intents": { "wrapper": { "typeIdentifier": 12 } } }
```

Used for file/image/audio inputs that come from another intent's output. Same `typeIdentifier` field as `primitive`. **`Discovery.swift` does not handle this wrapper kind**, so action-relay falls back to `.primitive(.string)` for these parameters and the resulting MCP schema is wrong.

### `searchCriteria` *(parser gap — see parser-notes.md)*

```json
{ "searchCriteria": { "wrapper": { "typeIdentifier": 0 } } }
```

Used for the `criteria` parameter on system Search intents (Notes, Mail, Books, Journal, App Store). Same `typeIdentifier` field as `primitive`. **Discovery.swift does not handle this wrapper kind** — falls back to string.

---

## `typeSpecificMetadata` — defaults and per-type hints

`typeSpecificMetadata` is an **alternating array** of `[key, value, key, value, …]` pairs. Each key is a string starting with `LNValueTypeSpecificMetadataKey…` or `LNValueTypeMetadataKey…`, and each value is a tagged dict carrying the actual data.

### Common keys

| Key | Meaning | Example value |
|---|---|---|
| `LNValueTypeSpecificMetadataKeyDefaultValue` | The parameter default | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyNumberLowerBound` | Minimum number | `{"double": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyNumberUpperBound` | Maximum number | `{"double": {"wrapper": 99999999}}` |
| `LNValueTypeMetadataKeyNumberRangeType` | Open/closed/half-open | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyNumberControlStyle` | UI control hint (slider/stepper) | `{"int": {"wrapper": 1}}` |
| `LNValueTypeMetadataKeyStringMultiline` | Whether the text input is multiline | `{"int": {"wrapper": 1}}` |
| `LNValueTypeMetadataKeyStringKeyboardType` | Keyboard type hint | `{"int": {"wrapper": 4}}` |
| `LNValueTypeMetadataKeyStringCapitalizationType` | Capitalization mode | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyStringSmartQuotes` | Smart quotes on/off | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyStringAutocorrect` | Autocorrect on/off | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyStringSmartDashes` | Smart dashes on/off | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyFileSupportedTypes` | UTI types accepted for file params | `{"array": {"elements": [{"string": {"wrapper": "public.image"}}, …]}}` |
| `LNValueTypeMetadataKeyBoolTrueDisplayName` | Display label for `true` | `{"staticDeferredLocalizedString": {"wrapper": {"key": "Encrypt"}}}` |
| `LNValueTypeMetadataKeyBoolFalseDisplayName` | Display label for `false` | `{"staticDeferredLocalizedString": {"wrapper": {"key": "Decrypt"}}}` |
| `LNValueTypeMetadataKeyMeasurementUnitType` | Specific unit (e.g. seconds) | `{"int": {"wrapper": 7}}` |
| `LNValueTypeMetadataKeyMeasurementDefaultUnitSymbol` | Display symbol | `{"string": {"wrapper": "s"}}` |
| `LNValueTypeMetadataKeyMeasurementUnitAdjustsForLocale` | Locale-aware unit | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyMeasurementSupportsNegativeNumbers` | Allow negatives | `{"int": {"wrapper": 0}}` |
| `LNValueTypeMetadataKeyDateFormat` | Date format style | `{"int": {"wrapper": 2}}` |
| `LNValueTypeMetadataKeyPersonParameterMode` | Email vs phone vs name for Person params | `{"string": {"wrapper": "email"}}` |

### Default value encoding

Every default value is wrapped as `{<typeKey>: {"wrapper": <value>}}`. Type keys observed:

- `string` → `{"string": {"wrapper": "World"}}`
- `int` → `{"int": {"wrapper": 5}}` (also used for **bool defaults**: 0 = false, 1 = true)
- `double` → `{"double": {"wrapper": 3.14}}`
- `array` → `{"array": {"elements": [{"string": …}, …]}}`
- `staticDeferredLocalizedString` → `{"staticDeferredLocalizedString": {"wrapper": {"key": "…"}}}` (used for boolean display labels, not parameter defaults)

### Critical detail — DefaultValue is not always at index 0

`typeSpecificMetadata` can contain many entries in any order. The default value key may appear anywhere. For example, `Actions.app/CreateColorImageIntent/opacity` orders its metadata as:

```
[NumberLowerBound, NumberControlStyle, NumberRangeType, NumberUpperBound, DefaultValue, …]
```

So the default is at index 4. **You must scan the entire array for the key** — checking only index 0 will miss defaults. (This is a current bug in `Discovery.swift`; see `parser-notes.md`.)

---

## Enum object

Two encodings exist depending on the compiler version. `Discovery.swift` handles both.

### Array form

```json
{
  "enums": [
    {
      "identifier": "Target",
      "displayTypeName": { "key": "Target" },
      "cases": [
        {
          "identifier": "app",
          "displayRepresentation": { "title": { "key": "TargetApp" } }
        },
        { "identifier": "all", "displayRepresentation": { "title": { "key": "TargetAll" } } },
        ...
      ]
    }
  ]
}
```

### Dict form

```json
{
  "enums": {
    "Target": {
      "cases": [ … ]
    }
  }
}
```

In both cases, `identifier` is the key referenced by `linkEnumeration.wrapper.identifier` from a parameter. `cases[].identifier` is the raw value passed at runtime. `cases[].displayRepresentation.title.key` is the label.

Some enum cases carry additional `cases[].assistantDefinedSchemas` and `availabilityAnnotations` which are safely ignored unless you're integrating with Apple Intelligence.

---

## Entity and query objects

These are richer and used less often by the workflow runner — entities are resolved by entity ID strings at execution time, so for most parameter-passing tasks you only need to know "this parameter takes an entity of type X" and "the user must already have the ID".

### Entity

```json
{
  "entities": [
    {
      "identifier": "Notes.NoteEntity",
      "typeName": "NoteEntity",
      "displayRepresentation": { "title": { "key": "Note" } },
      "properties": [ … ]
    }
  ]
}
```

`typeName` is the value referenced by `entity.wrapper.typeName` from a parameter. `properties` describes the entity's keypath-addressable fields (used for `EntityQueryProperty` lookups).

### Query

```json
{
  "queries": [
    {
      "identifier": "Notes.NoteQuery",
      "entityType": "NoteEntity",
      "properties": [ … ],
      "predicates": [ … ]
    }
  ]
}
```

Queries describe how the system finds entities by predicate. Most of the time you don't construct queries at the workflow level — the system resolves entity-typed parameters from string IDs the user has copied from Shortcuts or from a previous action's output.

---

## What action-relay reads (and doesn't)

`Discovery.swift` extracts:

- `actions` — every entry, but only ones with `isDiscoverable: true` are surfaced as MCP tools.
- For each action: `identifier`, `title.key`, `descriptionMetadata.descriptionText.key`, `parameters`, `outputType`, `isDiscoverable` (from either `visibilityMetadata.isDiscoverable` or top-level), `openAppWhenRun`, `mangledTypeName`.
- For each parameter: `name`, `title.key`, description from either `parameterDescription.key` or `descriptionMetadata.descriptionText.key`, `valueType` (with the wrapper-kind decoding above), `isOptional`, default from `typeSpecificMetadata` (index-0 only — see bug note).
- `enums` — both encodings.

Everything else is ignored. See `parser-notes.md` for the concrete gaps and how to extend.
