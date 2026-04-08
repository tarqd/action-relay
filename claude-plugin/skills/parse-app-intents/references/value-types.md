# Value Types & Wrapper Kinds

This file is the lookup table for **decoding any `valueType` block** you encounter in `extract.actionsdata`.

## Wrapper kinds

Every `valueType` is an object with exactly one key. The seven kinds observed across 33 surveyed apps:

| Kind | Inner shape (after `.wrapper`) | Action-relay support | Maps to |
|---|---|---|---|
| `primitive` | `{"typeIdentifier": <int>}` | ✅ | `ValueType.primitive(PrimitiveType)` or `.intentFile` for ID 12 |
| `linkEnumeration` | `{"identifier": "<EnumName>"}` | ✅ | `ValueType.linkEnumeration(identifier:)` — look up cases in top-level `enums` |
| `entity` | `{"typeName": "<EntityName>"}` | ✅ | `ValueType.entity(typeName:)` — opaque entity ID at runtime |
| `array` | `{"capabilities": <int>, "memberValueType": <valueType>}` | ✅ | `ValueType.array(memberType:)` — recurse into `memberValueType` |
| `measurement` | `{"unitType": <int>}` | ✅ | `ValueType.measurement(unitType:)` |
| `intents` | `{"typeIdentifier": <int>}` | ❌ | falls through → `.primitive(.string)` (incorrect — see parser-notes.md) |
| `searchCriteria` | `{"typeIdentifier": <int>}` | ❌ | falls through → `.primitive(.string)` |

**Older metadata may omit the `wrapper` layer for `linkEnumeration` and `entity`** — the inner fields appear directly under the wrapper kind. `Discovery.swift` checks both shapes; you should too if rolling your own parser.

---

## Primitive type identifiers

The `typeIdentifier` integer inside a `primitive` (or `intents` / `searchCriteria`) wrapper. The eight values observed in the wild across all surveyed apps:

| ID | Type | Swift equivalent | MCP/JSON-Schema mapping (per `SchemaGenerator.swift`) |
|---|---|---|---|
| 0  | string       | `String`                  | `{"type": "string"}` |
| 1  | bool         | `Bool`                    | `{"type": "boolean"}` |
| 2  | integer      | `Int`                     | `{"type": "integer"}` |
| 7  | double       | `Double`                  | `{"type": "number"}` |
| 8  | date         | `Date`                    | `{"type": "string", "format": "date-time"}` |
| 10 | location     | `CLLocationCoordinate2D`  | `{"type": "object", "properties": {"latitude": ..., "longitude": ...}}` |
| 11 | URL          | `URL`                     | `{"type": "string", "format": "uri"}` |
| 12 | intentFile   | `IntentFile`              | `{"type": "string", "description": "File path"}` |

**IDs 3, 4, 5, 6, 9 were NOT observed** in any of the 33 surveyed apps as of the most recent scan. They likely correspond to types that exist in `AppIntents.framework` but aren't in common use:

- 3 / 4 / 5 / 6 — probably reserved for unsigned/sized integer variants (Int8/Int16/UInt8/UInt16) or for Decimal
- 9 — possibly TimeInterval or DateComponents

If you encounter one in the wild, add it to `parser-notes.md` and to `Discovery.PrimitiveType` with the inferred Swift type.

### Verifying the table

Run the unhandled-types recipe from `recipes.md` against your installed apps to confirm no new IDs have appeared:

```bash
python3 -c '
import json, os
KNOWN = {0,1,2,7,8,10,11,12}
seen = set()
for root in ["/Applications","/System/Applications","/System/Applications/Utilities"]:
    if not os.path.isdir(root): continue
    for entry in os.listdir(root):
        if not entry.endswith(".app"): continue
        p = os.path.join(root, entry, "Contents/Resources/Metadata.appintents/extract.actionsdata")
        if not os.path.exists(p): continue
        try: d = json.load(open(p))
        except: continue
        def walk(vt):
            if not isinstance(vt, dict): return
            for k, v in vt.items():
                if k in ("primitive","intents","searchCriteria") and isinstance(v, dict):
                    w = v.get("wrapper", {})
                    if isinstance(w, dict) and "typeIdentifier" in w:
                        seen.add(w["typeIdentifier"])
                if k == "array" and isinstance(v, dict):
                    walk((v.get("wrapper") or {}).get("memberValueType"))
        for a in (d.get("actions") or {}).values():
            for p2 in a.get("parameters", []):
                walk(p2.get("valueType"))
            walk(a.get("outputType"))
print("Type IDs in use:", sorted(seen))
print("Unknown to parser:", sorted(seen - KNOWN))
'
```

---

## Mangled Swift type names

Each action carries one or two mangled type name fields:

- `mangledTypeName` — the legacy form
- `mangledTypeNameV2` — the current form
- `mangledTypeNameByBundleIdentifier` / `…V2` — alternate names per bundle when the intent is shared across multiple bundle IDs

The format is standard Swift name mangling. Example from the example app:

```
18ActionRelayExample11GreetIntentV
```

Decoded:

| Token | Meaning |
|---|---|
| `18` | length of next identifier |
| `ActionRelayExample` | module name (length 18) |
| `11` | length of next identifier |
| `GreetIntent` | type name (length 11) |
| `V` | type kind = `struct` (`C` = class, `O` = enum) |

To decode any mangled name:

```bash
echo '$s18ActionRelayExample11GreetIntentV' | swift demangle
# → ActionRelayExample.GreetIntent
```

(Note the `$s` prefix — the swift demangler expects either the bare mangled name or a fully-qualified `$s…` symbol.)

You'll need these names if you're:

- Writing a Frida script that hooks the intent's `perform()` at runtime
- Doing dylib injection and resolving the type via `_typeByName`
- Cross-referencing the intent against `class-dump`/`nm` output of the app binary

---

## Localization wrappers (recap)

Almost every "string" field in the schema is a localization wrapper:

```json
{
  "alternatives": [],
  "key": "The actual text",
  "table": "OptionalLocalizationTable"
}
```

Reach for `.key` first. `alternatives` matters only for natural-language matching (Siri / search), and `table` is the .strings table the value came from.

A tighter variant carries `staticDeferredLocalizedString`:

```json
{
  "staticDeferredLocalizedString": {
    "wrapper": { "key": "Encrypt", "alternatives": [] }
  }
}
```

This appears inside `typeSpecificMetadata` value blocks (e.g. `BoolTrueDisplayName`).
