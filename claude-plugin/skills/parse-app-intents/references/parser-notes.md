# Parser Notes — what action-relay handles, where it doesn't

This file maps the contents of `extract.actionsdata` against the current `Sources/action-relay/Discovery.swift` parser. Read this before extending the parser, before claiming "action-relay is broken", or before deciding whether to hand-roll a workflow plist that bypasses the parser entirely.

The source of truth is `Sources/action-relay/Discovery.swift`. The findings here were gathered from a survey of 33 installed apps with App Intents on a stock macOS host. If you change the parser, re-run the recipes in `recipes.md` to update this file.

---

## What the parser handles correctly

| Concept | Where in `Discovery.swift` | Verified against |
|---|---|---|
| File location (both `Resources/Metadata.appintents/...` and `Contents/Metadata.appintents/...`) | `findActionsData(appPath:)` | every surveyed app |
| Bundle ID + display name from `Info.plist` | `readBundleInfo(appPath:)` | every surveyed app |
| Action discovery via `actions` dict | `parseActions(_:)` | 33 apps |
| Action title via `title.key` (with fallback to identifier) | `parseAction(...)` | 33 apps |
| Description via `descriptionMetadata.descriptionText.key` | `parseAction(...)` | 33 apps |
| `mangledTypeName`, `isDiscoverable`, `openAppWhenRun` | `parseAction(...)` | 33 apps |
| `visibilityMetadata.isDiscoverable` (preferred) with top-level fallback | `parseAction(...)` | 33 apps |
| Parameter `name` and `title.key` | `parseParameter(_:)` | 33 apps |
| Parameter description via either `parameterDescription.key` or `descriptionMetadata.descriptionText.key` | `parseParameter(_:)` | 33 apps |
| Parameter `isOptional` | `parseParameter(_:)` | 33 apps |
| `valueType.primitive.wrapper.typeIdentifier` for IDs 0,1,2,7,8,10,11,12 | `parseValueType(_:)` | 33 apps |
| `valueType.linkEnumeration` (both with and without `wrapper` layer) | `parseValueType(_:)` | 33 apps |
| `valueType.entity` (both shapes) | `parseValueType(_:)` | 33 apps |
| `valueType.array.memberValueType` (recursive) | `parseValueType(_:)` | 33 apps |
| `valueType.measurement.unitType` | `parseValueType(_:)` | 33 apps |
| Both encodings of `enums` (array and dict) | `parseEnums(_:)` | 33 apps |
| Default values from `typeSpecificMetadata` for `string`, `int`, `double`, and `bool`-encoded-as-int | `parseDefaultFromTypeSpecificMetadata(_:valueType:)` | most defaults; **see bug below** |

---

## Historical parser gaps (now fixed)

The three gaps documented below were the state of `Discovery.swift` before the parser was extended. They are kept here for context — the fix sketches were applied and a host-wide rescan reports zero remaining gaps. If you re-discover any of these symptoms, it means a regression; reach for the original fix.

### 1. `intents` wrapper kind is not handled — FIXED

**Symptom**: parameters that take a file/image/audio input from a previous action's output get typed as `string` in the MCP schema, even though they should be `intentFile` (or a richer file-input type).

**Root cause**: `Discovery.parseValueType` checks for `primitive`, `linkEnumeration`, `entity`, `array`, and `measurement`, but not for `intents`. Falls through to `nil`, which `parseParameter` then defaults to `.primitive(.string)`.

**Real shape**:

```json
{ "intents": { "wrapper": { "typeIdentifier": 12 } } }
```

The `typeIdentifier` field has the same encoding as `primitive` — 12 = `intentFile` is the only value observed.

**Affected apps observed** (~30 parameters across 7 apps):

- **Notes.app** — `AddFileAttachmentLinkAction.file`
- **Mail.app** — (file inputs in compose intents)
- **Shortcuts.app** — `AddShortcutToHomeScreenAction.image`
- **Preview.app** — `ExportIntent.folder`
- **VoiceMemos.app** — `RCImportRecording.audioFile`
- **Actions.app** (Sindre Sorhus utility) — at least 20 parameters across `EncryptFile`, `OverwriteFile`, `ParseCSVIntent`, `ScanQRCodesInImageIntent`, `MergeDictionariesIntent`, `GetImageCaptureDate`, `TranscribeAudioIntent`, etc.
- **UlyssesMac.app** — `ImportFileIntent.file`, `ULAttachIntent.image`, `ULInsertImageIntent.image`
- **MindNode.app** — `ImportDocumentIntent.document`
- **Ghostty.app** — `NewTerminalIntent.workingDirectory`
- **Sofa.app** — `AddManualItemToListIntent.photo`, `AddManualItemToLogbookIntent.photo`

**Suggested fix**: extend `parseValueType` to recognize `intents` and treat it identically to `primitive`. The minimal change:

```swift
// Inside parseValueType, after the primitive branch:
if let intents = dict["intents"] as? [String: Any],
   let wrapper = intents["wrapper"] as? [String: Any],
   let typeID = wrapper["typeIdentifier"] as? Int {
    if let pt = PrimitiveType(rawValue: typeID) {
        return .primitive(pt)
    }
    if typeID == 12 {
        return .intentFile
    }
    return .unknown(typeIdentifier: typeID)
}
```

A more accurate model would introduce a separate `ValueType.intentInput(typeIdentifier:)` case if the runtime parameter encoding differs, but for the IDs observed (only 12), treating `intents` as `primitive` is sufficient at the schema level.

### 2. `searchCriteria` wrapper kind is not handled — FIXED

**Symptom**: the `criteria` parameter on system Search intents is typed as `string` (which happens to be correct in most cases — see below).

**Root cause**: same as above. Falls through to `nil` → defaults to `.primitive(.string)`.

**Real shape**:

```json
{ "searchCriteria": { "wrapper": { "typeIdentifier": 0 } } }
```

`typeIdentifier: 0` is the only value observed — string queries.

**Affected apps observed**:

- **Notes.app** — `ShowNotesAppSearchResultsLinkAction.criteria`
- **Mail.app** — `SearchMailIntent.criteria`
- **Books.app** — `SearchBooksAppIntent.criteria`
- **Journal.app** — `SearchEntriesIntent.criteria`
- **App Store.app** — `SystemSearchIntent.criteria`
- **UlyssesMac.app** — `QuickOpenIntent.criteria`

**Why it's mostly fine**: the parser falls back to `string`, and the runtime accepts a string query. So MCP tools work end-to-end. The reason to fix it anyway is honesty — the schema should reflect the declared type, and a future `searchCriteria` with a non-string typeIdentifier would silently break.

**Suggested fix**: same shape as the `intents` fix above.

### 3. `typeSpecificMetadata` default-value extraction only looks at index 0 — FIXED

**Symptom**: parameters whose default is not the first metadata entry have their default silently ignored. Action-relay then surfaces the parameter as required (no `default` in the MCP schema), and the runtime crashes with `LNContextErrorDomain code 2002` if the LLM omits the parameter.

**Root cause**: `parseDefaultFromTypeSpecificMetadata` reads `arr[0]` and `arr[1]` only:

```swift
guard let arr = value as? [Any], arr.count >= 2,
      let key = arr[0] as? String,
      key == "LNValueTypeSpecificMetadataKeyDefaultValue",
      ...
```

The `typeSpecificMetadata` array is actually an alternating `[key, value, key, value, ...]` structure containing multiple independent metadata entries. The default value key may appear at any even index.

**Concrete example**: `Actions.app/CreateColorImageIntent.opacity` has its `typeSpecificMetadata` ordered as:

```
[NumberLowerBound, value,
 NumberControlStyle, value,
 NumberRangeType, value,
 NumberUpperBound, value,
 LNValueTypeSpecificMetadataKeyDefaultValue, value]   ← index 8 (key) / index 9 (value)
```

The parser reads index 0 (`NumberLowerBound`), sees it's not `DefaultValue`, returns `nil`, and the default is lost.

**Suggested fix**: scan all even indices for the default key.

```swift
private static func parseDefaultFromTypeSpecificMetadata(
    _ value: Any?, valueType: ValueType
) -> DefaultValue? {
    guard let arr = value as? [Any] else { return nil }
    var i = 0
    while i + 1 < arr.count {
        guard let key = arr[i] as? String else { i += 2; continue }
        if key == "LNValueTypeSpecificMetadataKeyDefaultValue",
           let valDict = arr[i + 1] as? [String: Any] {
            // existing decoding logic on valDict ...
            return decoded
        }
        i += 2
    }
    return nil
}
```

Run the recipe in `recipes.md` ("Find every parameter where DefaultValue is NOT at index 0") to enumerate every affected parameter on the host before and after the fix.

## Remaining gaps

### 4. `resolvableInputTypes` is ignored

**Symptom**: The MCP schema only reflects the declared `valueType`, not the broader set of types the system would coerce on the user's behalf. This is intentional (the schema should describe the canonical type), but worth noting if you're surprised that an `integer` parameter accepts a string at runtime.

**Where**: `parseParameter` reads `valueType` only.

**Whether to fix**: probably no. The MCP layer doesn't have a vocabulary for "this parameter accepts any of these types". Document instead.

### 5. Top-level `entities` and `queries` are not parsed

**Symptom**: when an action has an entity-typed parameter, the MCP tool exposes it as `{"type": "string", "description": "Entity ID for <typeName>"}` and the LLM has to guess where to get the ID from. Without parsing the `queries` table, action-relay can't surface "to find a Note, query Notes.NoteQuery with these predicates".

**Where**: `Discovery.parse(appPath:)` reads `actions` and `enums` only.

**Whether to fix**: high-value but a larger change. Would let MCP tools advertise companion query tools per entity type.

---

## Testing the parser after a change

Always re-run against the sample apps before claiming a fix:

```bash
swift build && \
.build/debug/action-relay generate ActionRelayExample && \
.build/debug/action-relay generate Notes && \
.build/debug/action-relay generate UTM
```

For deeper validation, run the gap-finding recipes from `recipes.md` and confirm the gap counts go down (or to zero).
