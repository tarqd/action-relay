# Cherri Stdlib: Core Actions

Condensed reference for the most-used Cherri standard library actions. Each action lists its signature, a short description, and — where useful — parameter notes and a one-line example.

## Text

Include:

```cherri
#include 'actions/text'
```

### Speech & audio

```cherri
define(text word): text
```
Returns the dictionary definition of `word`.

```cherri
listen(stopListeningTrigger ?stopListening = "After Pause", language ?language): text
```
Dictate audio to text. `stopListeningTrigger` is one of `After Pause | After Short Pause | On Tap`. `language` is a BCP-style enum (`en_US`, `fr_FR`, `de_DE`, `jp_JP`, `ko_KR`, `zh_CN`, `zh_TW`, `es_ES`, `it_IT`, `nl_NL`, `ar_AE`, `en_GB`, `id_ID`, `pl_PL`, `pt_BR`, `ru_RU`, `th_TH`, `tr_TR`, `vn_VN`).

```cherri
makeSpokenAudio(text text, number ?rate, number ?pitch)
```
Synthesize speech audio from text with optional rate/pitch.

```cherri
speak(text prompt, bool ?waitUntilFinished = true, text ?language)
```
Speak `prompt` aloud. Blocks until finished unless `waitUntilFinished = false`.

```cherri
transcribeText(variable audio): text
```
Transcribe an audio variable into text.

```cherri
getEmojiName(text emoji): text
```
Return the human-readable name for an emoji.

```cherri
getText(variable input): text
```
Coerce any input to text.

```cherri
getTextFromImage(variable image): text
```
OCR: extract text from an image variable.

### Regular expressions

```cherri
matchText(text regexPattern, text text, bool ?caseSensitive = true)
```
Run a regex against `text`. Returns a matches variable you feed into the group helpers below.

```cherri
getMatchGroup(variable matches, number index)
```
Get capture group at `index` (1-based) from a `matchText` result.

```cherri
getMatchGroups(variable matches)
```
Return all capture groups from a `matchText` result.

Example:
```cherri
@m = matchText("(\\d+)-(\\d+)", "12-34")
@first = getMatchGroup(m, 1)
```

### Rich text / markup

```cherri
getRichTextFromMarkdown(text markdown): text
```
Convert Markdown to rich text.

```cherri
getRichTextFromHTML(text html): text
```
Convert HTML to rich text.

```cherri
makeMarkdown(text richText): text
```
Convert rich text to Markdown.

```cherri
makeHTML(text input, bool ?makeFullDocument = false): text
```
Convert rich text to HTML. `makeFullDocument = true` wraps it in `<html>...</html>`.

### Text editing / case

```cherri
lowercase(text text): text
```
All lowercase.

```cherri
uppercase(text text): text
```
All uppercase.

```cherri
capitalize(text text): text
```
Sentence case.

```cherri
capitalizeAll(text text): text
```
Capitalize every word.

```cherri
titleCase(text text): text
```
Title Case.

```cherri
alternatingCase(text text): text
```
aLtErNaTiNg case.

```cherri
trimWhitespace(text text): text
```
Strip leading/trailing whitespace.

```cherri
correctSpelling(text text): text
```
Spell-correct the input.

```cherri
containsText(text subject, text text, bool ?caseSensitive = true)
```
True if `text` occurs in `subject`. (Implemented via `matchText` under the hood.)

```cherri
replaceText(text find, text replacement, text subject, bool ?caseSensitive = true, bool ?regExp = false): text
```
Replace occurrences. Set `regExp = true` to treat `find` as a regex.

```cherri
splitText(text text, text ?separator = "\n"): array
```
Split into an array by separator. Default splits on newlines.

```cherri
joinText(variable text, text ?glue = "\n"): text
```
Join an array variable back into a string. Default glue is newline.

---

## Math

Include:

```cherri
#include 'actions/math'
```

```cherri
calculate(calculationOperation operation, number operandOne, number ?operandTwo): number
```
Single- or two-operand math. `calculationOperation` enum values: `x^2`, `х^3`, `x^у`, `e^x`, `10^x`, `In(x)` (natural log), `log(x)`, `√x`, `∛x`, `x!`, `sin(x)`, `cos(X)`, `tan(x)`, `abs(x)`. Two-operand forms use `operandTwo` (e.g. `x^у`).

```cherri
statistic(statisticOperations operation, variable input)
```
Run a statistic over an array/list input. Operations: `Average | Minimum | Maximum | Sum | Median | Mode | Range | Standard Deviation`.

### Rounding

All three rounding actions take the same `rounding` enum: `Ones Place | Tens Place | Hundreds Place | Thousands | Ten Thousands | Hundred Thousands | Millions`.

```cherri
round(number number, rounding ?roundTo = "Ones Place")
```
Standard round (half-away).

```cherri
floor(number number, rounding ?roundTo = "Ones Place")
```
Always round down.

```cherri
ceil(number number, rounding ?roundTo = "Ones Place")
```
Always round up.

---

## Basic

Basic actions are **automatically included** — no `#include` required.

### Core utilities

```cherri
comment(rawtext text)
```
Emit an explicit Comment action in the resulting shortcut. (For in-source comments, just use `#`.)

```cherri
count(variable input, countType ?type = "Items"): number
```
Count things in `input`. `countType`: `Items | Characters | Words | Sentences | Lines`.

```cherri
getObjectOfClass(text class, variable from)
```
Extract the object of a given class from a variable.

```cherri
typeOf(variable input): text
```
Return the type name of a variable.

```cherri
nothing()
```
Clears the current action output (a "Nothing" action).

```cherri
number(variable number): number
```
Coerce a variable to a number value.

```cherri
stop()
```
Halts the shortcut immediately.

### Control flow

```cherri
wait(number seconds)
```
Sleep for `seconds` seconds.

```cherri
waitToReturn()
```
Pauses until the user manually returns to the Shortcuts app.

### Notifications / dialogs

```cherri
alert(text alert, text ?title)
```
Show an alert with OK only. Execution continues after dismissal.

```cherri
confirm(text alert, text ?title)
```
Show an alert with OK + Cancel. Cancel stops the shortcut.

```cherri
prompt(text prompt, inputType ?inputType = "Text", text ?defaultValue, text ?multiline = true)
```
Ask the user for input. `inputType`: `Text | Number | URL | Date | Time | Date and Time`.

```cherri
showNotification(text body, text ?title, bool ?playSound = true, variable ?attachment)
```
Post a system notification. `attachment` may be an image/file variable.

### Output

```cherri
show(text input)
```
Show-result action — surfaces `input` in the UI.

```cherri
output(text output)
```
Stop and output `output`. Silent if there is no output destination.

```cherri
mustOutput(text output, text response)
```
Stop and output `output`; if nowhere to output, emit `response` instead.

```cherri
outputOrClipboard(text output)
```
Stop and output `output`; if nowhere to output, copy to clipboard.

```cherri
quicklook(variable input)
```
Preview `input` in Quick Look.

```cherri
contentGraph(variable input)
```
Display `input` as a content graph (chart).

### Search

```cherri
search(text query, number ?limit = 5, array ?resultType = [Calendar Events Contacts Mail Messages Notes Photos Reminders Voice Recordings Bookmarks]): array
```
Search/Spotlight. `resultType` is an array of category names to include.

---

## Scripting

Include:

```cherri
#include 'actions/scripting'
```

### App ID shorthands

These string literals are recognized anywhere an `appID` is expected (resolved at compile time). Use them in place of reverse-DNS bundle IDs:

`appstore`, `files`, `shortcuts`, `safari`, `facetime`, `notes`, `phone`, `reminders`, `mail`, `music`, `calendar`, `maps`, `contacts`, `health`, `photos`.

### App control

```cherri
openApp(text appID)
```
Launch an app.

```cherri
hideApp(text appID)
```
Hide a single app.

```cherri
hideAllApps(text ...?except)
```
Hide every app; variadic `except` list stays visible.

```cherri
quitApp(text appID)
```
Quit an app.

```cherri
quitAllApps(text ...?except)
```
Quit every app; variadic `except` list stays open.

```cherri
killApp(text appID)
```
Force-kill an app. Will not prompt to save changes.

```cherri
killAllApps(text ...?except)
```
Force-kill all apps (variadic exceptions). Destructive — no save prompts.

```cherri
splitApps(text firstAppID, text secondAppID, appSplitRatio ?ratio = "half")
```
Split-screen two apps. `appSplitRatio`: `half | thirdByTwo`.

### Dictionaries

```cherri
getDictionary(variable input): dictionary
```
Coerce input (e.g. JSON text) to a dictionary.

```cherri
getKeys(dictionary dictionary): array
```
Array of keys.

```cherri
getValues(dictionary dictionary): array
```
Array of values.

```cherri
getValue(dictionary dictionary, text key)
```
For **constant** dictionaries only. For regular dict variables, prefer `dictionary['key']` subscript syntax.

```cherri
setValue(variable dictionary, text key, text value)
```
Assign `key -> value` in a dictionary variable.

### Items (generic)

```cherri
getName(variable item)
```
Get an item's name.

```cherri
setName(variable item, text name, bool ?includeFileExtension = false)
```
Set an item's name. Set `includeFileExtension = true` when `name` already contains the extension.

### Lists

```cherri
list(text ...listItem)
```
Build a list literal from variadic items.

```cherri
chooseFromList(variable list, text ?prompt, bool ?selectMultiple = false, bool ?selectAll = false)
```
Prompt user to pick from `list`. With `selectMultiple = true`, returns an array.

```cherri
getFirstItem(variable list)
```
First item.

```cherri
getLastItem(variable list)
```
Last item.

```cherri
getRandomItem(variable list)
```
Random item.

```cherri
getListItem(variable list, number index)
```
Item at `index`. **Shortcuts is 1-indexed.**

```cherri
getListItems(variable list, number start, number end): array
```
Slice from `start` to `end` (inclusive, 1-based).

### Measurement

Both measurement actions share the `measurementUnitType` enum: `Acceleration | Angle | Area | Concentration Mass | Dispersion | Duration | Electric Charge | Electric Current | Electric Potential Difference | V Electric Resistance | Energy | Frequency | Fuel Efficiency | Illuminance | Information Storage | Length | Mass | Power | Pressure | Speed | Temperature | Volume`.

```cherri
measurement(text magnitude, measurementUnitType unitType, text unit)
```
Create a measurement value (e.g. `measurement("10", Length, "km")`).

```cherri
convertMeasurement(variable measurement, measurementUnitType unitType, text unit)
```
Convert a measurement to another unit of the same `unitType`.

### Numbers

```cherri
formatNumber(number number, number ?decimalPlaces = 2): number
```
Format to fixed decimal places.

```cherri
getNumbers(variable input): number
```
Extract numbers from arbitrary input.

```cherri
randomNumber(number min, number max): number
```
Random integer in `[min, max]`.

### Passwords

```cherri
searchPasswords(text query)
```
Search entries in the Passwords app.

### System

```cherri
dismissSiri()
```
Dismiss the Siri UI.

---

## Builtin

Built-in actions live in the Cherri compiler itself — they translate to standard actions under the hood, so **no `#include` is needed**.

```cherri
containsText(text subject, text text, bool ?caseSensitive = true)
```
Built-in shorthand that lowers to a `matchText` check for `text` inside `subject`. (Same name as the text-category action; the compiler picks the right implementation.)

```cherri
embedFile(text filePath)
```
**Base64-encode a local file at compile time** and embed it as a Text action in the shortcut. The resulting string can be fed to `base64Decode` at runtime to recover bytes (audio, image, etc.).

```cherri
const audioFile = embedFile("music/playme.mp3")
const audio = base64Decode(audioFile)
playSound(audio)
```

```cherri
makeVCard(...)
```
Build a vCard without hand-writing the format. Useful for custom menu items (can embed a local image as the vCard photo). See the vCards docs for the full signature.

```cherri
rawAction(...)
```
Escape hatch: emit a shortcut action by its raw identifier and parameter dictionary, for actions Cherri doesn't model natively. See the raw-actions docs for the signature.

---

## Stdlib functions (`#include 'stdlib'`)

These are Cherri **functions** (not actions) provided by the standard library. Include with:

```cherri
#include 'stdlib'
```

Only functions you actually call get emitted into the compiled shortcut.

```cherri
chooseFromVCard(array items, text prompt)
```
Prompt the user to choose from an array of vCards (see `makeVCard`). Returns the chosen vCard item. Typically combined with `actions/scripting` + `actions/text`.

```cherri
runJS(text script)
```
Run JavaScript in a web-view context and return its output. Inside the script, append nodes to `document.body` to produce output. Pair with `embedFile` + `base64Decode` to ship a larger `.js` file instead of inlining.

```cherri
#include 'stdlib'
const jsFile = embedFile("path/to/index.js")
const jsCode = base64Decode(jsFile)
@result = runJS(jsCode)
show(result)
```
