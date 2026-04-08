# Parsing Recipes

Working `jq` and `python3` snippets for the most common questions you'll ask of an `extract.actionsdata` file. Every snippet here has been tested against real apps. Prefer these over rolling your own.

The recipes use `$F` as a placeholder for the actionsdata path. Set it once:

```bash
F=/System/Applications/Notes.app/Contents/Resources/Metadata.appintents/extract.actionsdata
# or, for the example app in this repo:
F=example-app/ActionRelayExample.app/Contents/Resources/Metadata.appintents/extract.actionsdata
```

---

## Discovery

### Find every app on the host that exposes App Intents

```bash
find /Applications /System/Applications /System/Applications/Utilities \
  -name extract.actionsdata 2>/dev/null
```

### Locate one app's actionsdata by app name

```bash
find /Applications /System/Applications -path "*<AppName>.app*extract.actionsdata" 2>/dev/null
```

### Confirm an app actually has any actions

```bash
jq '.actions | length' "$F"
```

`0` means the file exists but the app exposes no intents (some apps ship empty stubs).

---

## Action listing

### List every action identifier

```bash
jq -r '.actions | keys[]' "$F"
```

### List actions with their human-readable titles

```bash
jq -r '.actions | to_entries[] | "\(.key)\t\(.value.title.key)"' "$F"
```

### List only discoverable actions

```bash
jq -r '.actions | to_entries[] |
  select(.value.isDiscoverable == true or .value.visibilityMetadata.isDiscoverable == true) |
  "\(.key)\t\(.value.title.key)"' "$F"
```

### Count discoverable vs hidden actions

```bash
jq '[.actions[] | select(.isDiscoverable == true or .visibilityMetadata.isDiscoverable == true)] | length' "$F"
jq '.actions | length' "$F"
```

---

## Action inspection

### Dump one action in full

```bash
jq '.actions["<ActionIdentifier>"]' "$F"
```

### List one action's parameters with name + valueType + optionality

```bash
jq -r '.actions["<ActionIdentifier>"].parameters[] |
  "\(.name)\t\(.valueType | keys[0])\t\(.isOptional)"' "$F"
```

### Get the description and title of an action

```bash
jq -r '.actions["<ActionIdentifier>"] |
  "title: \(.title.key)\ndesc:  \(.descriptionMetadata.descriptionText.key)"' "$F"
```

### Get an action's mangled Swift type name (for runtime resolution)

```bash
jq -r '.actions["<ActionIdentifier>"].mangledTypeName' "$F"
```

### Demangle it

```bash
mangled=$(jq -r '.actions["<ActionIdentifier>"].mangledTypeName' "$F")
echo "\$s${mangled}" | swift demangle
```

### Get an action's full input schema in human form

```bash
jq -r '.actions["<ActionIdentifier>"].parameters[] |
  "- \(.name)" +
  (if .isOptional then " (optional)" else " (required)" end) +
  ": " + (.valueType | keys[0]) +
  " // " + (.parameterDescription.key // .descriptionMetadata.descriptionText.key // "no description")' "$F"
```

---

## ValueType decoding

### Pull the wrapper kind for every parameter in the file

```bash
jq -r '.actions | to_entries[] | .key as $aid |
  .value.parameters[] | "\($aid)\t\(.name)\t\(.valueType | keys[0])"' "$F"
```

### Find every parameter that uses a specific wrapper kind

```bash
jq -r --arg kind primitive '.actions | to_entries[] | .key as $aid |
  .value.parameters[] | select(.valueType[$kind]) |
  "\($aid)\t\(.name)"' "$F"
```

### Decode a primitive `typeIdentifier` to a Swift type name

```bash
jq -r '.actions["<ActionIdentifier>"].parameters[] |
  select(.valueType.primitive) |
  "\(.name): typeIdentifier=\(.valueType.primitive.wrapper.typeIdentifier)"' "$F" |
awk -F'=' '{
  m[0]="string"; m[1]="bool"; m[2]="integer"; m[7]="double"
  m[8]="date"; m[10]="location"; m[11]="url"; m[12]="intentFile"
  print $1 "=" (m[$2] ? m[$2] : "UNKNOWN("$2")")
}'
```

### List array-typed parameters with their member types

```bash
jq -r '.actions | to_entries[] | .key as $aid |
  .value.parameters[] | select(.valueType.array) |
  "\($aid)\t\(.name)\t\(.valueType.array.wrapper.memberValueType | keys[0])"' "$F"
```

---

## Default value extraction

Defaults live inside the `typeSpecificMetadata` array, NOT in a `defaultValue` field.

### Get the default value for one parameter (any index in typeSpecificMetadata)

```bash
jq -r '.actions["<ActionIdentifier>"].parameters[] |
  select(.name == "<paramName>") |
  .typeSpecificMetadata as $tsm |
  if $tsm == null then "no metadata"
  else
    [range(0; $tsm | length; 2) |
      select($tsm[.] == "LNValueTypeSpecificMetadataKeyDefaultValue") |
      $tsm[. + 1]] | first // "no default"
  end' "$F"
```

### List every parameter that has a default

```bash
jq -r '.actions | to_entries[] | .key as $aid |
  .value.parameters[] |
  .typeSpecificMetadata as $tsm |
  select($tsm != null and any($tsm[]; . == "LNValueTypeSpecificMetadataKeyDefaultValue")) |
  "\($aid)\t\(.name)"' "$F"
```

---

## Enums

### List all enums an app defines

```bash
jq -r '
  if (.enums | type) == "array" then
    .enums[] | .identifier
  else
    .enums | keys[]
  end' "$F"
```

### List the cases for one enum

```bash
jq -r --arg id "<EnumIdentifier>" '
  if (.enums | type) == "array" then
    .enums[] | select(.identifier == $id) | .cases[].identifier
  else
    .enums[$id].cases[].identifier
  end' "$F"
```

### Find every parameter that uses a particular enum

```bash
jq -r --arg id "<EnumIdentifier>" '.actions | to_entries[] | .key as $aid |
  .value.parameters[] | select(.valueType.linkEnumeration.wrapper.identifier == $id) |
  "\($aid)\t\(.name)"' "$F"
```

---

## Multi-app surveys (Python)

For anything that crosses multiple apps, drop into Python — `jq`'s file-by-file model gets unwieldy.

### Find every app that uses the `intents` wrapper kind

```python
import json, os
roots = ["/Applications", "/System/Applications", "/System/Applications/Utilities"]
for root in roots:
    if not os.path.isdir(root): continue
    for entry in os.listdir(root):
        if not entry.endswith(".app"): continue
        p = os.path.join(root, entry, "Contents/Resources/Metadata.appintents/extract.actionsdata")
        if not os.path.exists(p): continue
        try: d = json.load(open(p))
        except: continue
        for aid, a in (d.get("actions") or {}).items():
            for param in a.get("parameters", []):
                if "intents" in (param.get("valueType") or {}):
                    print(f"{entry}\t{aid}\t{param.get('name')}")
```

### Find every distinct primitive type ID in use across all apps

```python
import json, os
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
            for param in a.get("parameters", []):
                walk(param.get("valueType"))
            walk(a.get("outputType"))
print(sorted(seen))
```

### Find every distinct value-type wrapper kind in use across all apps

```python
import json, os
kinds = set()
for root in ["/Applications","/System/Applications","/System/Applications/Utilities"]:
    if not os.path.isdir(root): continue
    for entry in os.listdir(root):
        if not entry.endswith(".app"): continue
        p = os.path.join(root, entry, "Contents/Resources/Metadata.appintents/extract.actionsdata")
        if not os.path.exists(p): continue
        try: d = json.load(open(p))
        except: continue
        for a in (d.get("actions") or {}).values():
            for param in a.get("parameters", []):
                vt = param.get("valueType") or {}
                if isinstance(vt, dict): kinds.update(vt.keys())
print(sorted(kinds))
```

### Find apps where action-relay's parser would silently fall through to string

This catches both unknown wrapper kinds and the `intents` / `searchCriteria` gaps:

```python
import json, os
HANDLED = {"primitive", "linkEnumeration", "entity", "array", "measurement"}
KNOWN_PRIMITIVE_IDS = {0,1,2,7,8,10,11,12}
gaps = []
for root in ["/Applications","/System/Applications","/System/Applications/Utilities"]:
    if not os.path.isdir(root): continue
    for entry in os.listdir(root):
        if not entry.endswith(".app"): continue
        p = os.path.join(root, entry, "Contents/Resources/Metadata.appintents/extract.actionsdata")
        if not os.path.exists(p): continue
        try: d = json.load(open(p))
        except: continue
        for aid, a in (d.get("actions") or {}).items():
            for param in a.get("parameters", []):
                vt = param.get("valueType") or {}
                if not isinstance(vt, dict): continue
                kind = next(iter(vt.keys()), None)
                if kind not in HANDLED:
                    gaps.append((entry, aid, param.get("name"), f"unknown wrapper {kind}"))
                elif kind == "primitive":
                    tid = (vt.get("primitive", {}).get("wrapper") or {}).get("typeIdentifier")
                    if tid not in KNOWN_PRIMITIVE_IDS:
                        gaps.append((entry, aid, param.get("name"), f"unknown primitive id {tid}"))
for g in gaps:
    print("\t".join(map(str, g)))
print(f"\n{len(gaps)} gaps total")
```

### Find every parameter where DefaultValue is NOT at index 0 of typeSpecificMetadata

This is the parser bug surface — these defaults are currently being missed.

```python
import json, os
for root in ["/Applications","/System/Applications","/System/Applications/Utilities"]:
    if not os.path.isdir(root): continue
    for entry in os.listdir(root):
        if not entry.endswith(".app"): continue
        p = os.path.join(root, entry, "Contents/Resources/Metadata.appintents/extract.actionsdata")
        if not os.path.exists(p): continue
        try: d = json.load(open(p))
        except: continue
        for aid, a in (d.get("actions") or {}).items():
            for param in a.get("parameters", []):
                tsm = param.get("typeSpecificMetadata")
                if not isinstance(tsm, list) or len(tsm) < 4: continue
                keys = [tsm[i] for i in range(0, len(tsm), 2) if isinstance(tsm[i], str)]
                key = "LNValueTypeSpecificMetadataKeyDefaultValue"
                if key in keys and keys.index(key) != 0:
                    print(f"{entry}\t{aid}\t{param.get('name')}\tindex={keys.index(key)}")
```

---

## Getting an action's full schema as JSON Schema

If you need a quick MCP-compatible schema for an action without running the full action-relay binary, the formula is:

1. Read `.actions["<id>"].parameters[]`
2. For each parameter, decode `valueType` per the table in `value-types.md`
3. Mark required: `!isOptional && !hasDefault`
4. Return `{"type": "object", "properties": {...}, "required": [...]}`

For prototyping, just run the real generator:

```bash
swift run -c release action-relay generate <AppName> --json
```

(or use the existing tool definitions exposed via `action-relay serve <AppName>`).
