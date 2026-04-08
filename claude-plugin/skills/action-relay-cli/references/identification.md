# The identification workflow

Going from *"user asked for X"* to *"here is the runnable Cherri script"* requires a disciplined identification process. This file is the reference for that process.

Load this file when a task is vague, when the right app/action isn't obvious, or when the stdlib-vs-app-intent decision matters.

## Step 0 — Decompose the task

Before looking at any tooling, break the user's natural-language request into atomic steps. Each step should correspond to **one Shortcut action** (or at worst a few composed stdlib primitives).

Example task: *"Take the current Safari article, summarize it with Apple Intelligence, and text it to my brother."*

Decomposition:

1. Get the URL of the frontmost Safari tab.
2. Fetch the article text from that URL (reader-mode extraction).
3. Summarize the text.
4. Look up the brother's contact (or accept a phone number as input).
5. Send an iMessage.

Do this decomposition *before* reaching for tools. If the decomposition has gaps ("how do I get the brother's phone number?"), surface them to the user first rather than guessing.

## Step 1 — Prefer the Cherri stdlib

For each step in the decomposition, check whether the Cherri stdlib already has an action for it. Stdlib actions are always preferred: zero generation step, well-tested, consistent parameter types, available in every script.

### Fast lookups

```bash
# Fuzzy action search (works with partial / wrong names)
cherri --action=generateSummary
cherri --action=getCurrentURL
cherri --action=saveFile

# Browse a whole category
cherri --docs=web
cherri --docs=intelligence
cherri --docs=sharing
```

### Category map (which `#include` to use)

| Include                    | Typical actions |
|----------------------------|-----------------|
| `actions/web`              | `getCurrentURL`, `getArticle`, `getWebpageContents`, `downloadURL`, `formRequest`, `runJavaScriptOnWebpage` |
| `actions/pdf`              | `makePDF`, `getPDFText`, `makeImageFromPDFPage` |
| `actions/documents`        | `saveFile`, `openFile` — Finder actions; NOT gated by scripting toggle |
| `actions/mac`              | `runShellScript`, `takeInteractiveScreenshot`, `getApps`, `makeDiskImage` — scripting-gated |
| `actions/intelligence`     | `generateSummary`, `generateKeyPoints` — Apple Intelligence Writing Tools |
| `actions/sharing`          | `sendMessage`, `share`, `airdrop`, `setClipboard`, `getClipboard`, `findConversation` |
| `actions/scripting`        | Lists, measurements, app launch/kill — *not* `runShellScript` |
| `actions/text`             | String manipulation, regex, encoding |
| `actions/math`             | Arithmetic, statistics, random |
| `actions/device`           | Battery, clipboard, device info |
| `actions/media`, `actions/images`, `actions/photos` | Media capture, manipulation, library queries |
| `actions/calendar`, `actions/contacts`, `actions/reminders` | Built-in apps via stdlib (not the per-app generated libraries) |
| `actions/location`         | Current location, map links, directions |
| `actions/network`          | Wi-Fi, Bluetooth, airplane mode |
| `actions/crypto`           | Hashing, HMAC, base64 |
| `actions/translation`      | Translate text |
| `actions/a11y`             | Speak text, control VoiceOver |

Full stdlib coverage is in `cherri-script`'s `references/stdlib-*.md` files — load those when composing the actual script. This file covers the *identification* problem only.

## Step 2 — When the stdlib doesn't have it, pick an app

If a step isn't in the stdlib, it probably needs an App Intent from a specific macOS app. Identification heuristics:

- **Built-in Apple apps** ship intents but are *sometimes* also covered by stdlib categories. Prefer the stdlib version when it exists (it's simpler and doesn't need generation). When the stdlib version is missing a feature, fall back to `action-relay generate <App>`.
- **Third-party apps** require `action-relay generate`. Examples: UTM, Ghostty, Drafts, OmniFocus, Raycast, Things, iA Writer.
- **If the user named the app**, use that name. Don't second-guess their choice unless you have strong evidence (e.g. "user said 'terminal' but doesn't have Ghostty installed").
- **If the user named a domain** ("send a text", "check the weather"), reach for the stdlib first (`actions/sharing`, `actions/device`) before picking an app.
- **Ambiguous references** ("my editor", "the music app") require asking the user. Do not assume.

### Checking whether an app has App Intents

Fast probe:

```bash
find "/Applications/<AppName>.app" "/System/Applications/<AppName>.app" \
     -name extract.actionsdata 2>/dev/null
```

If nothing comes back, the app has no discoverable App Intents. Options:

1. Replan the step using a stdlib action (often `runShellScript`, `openURL`, or `setClipboard` can cover the gap).
2. Use a different app that exposes the functionality.
3. Tell the user the step isn't achievable with the App Intents surface.

A faster sanity check when you already think you know the app:

```bash
action-relay generate <AppName> -o /tmp/probe.cherri 2>&1 | head -5
```

If the exit is non-zero, read the error; if zero, open the file and look for the action.

## Step 3 — Generate the library

```bash
action-relay generate <App> -o <slug>-actions.cherri
```

Name the output file with a stable, lowercased slug so scripts can `#include` it reliably. Examples:

```bash
action-relay generate Notes -o notes-actions.cherri
action-relay generate Ghostty -o ghostty-actions.cherri
action-relay generate "Google Chrome" -o chrome-actions.cherri
```

Tilde-expand the output path if needed. Stick to a single directory per project so relative `#include` paths resolve consistently.

## Step 4 — Read the generated file to find the action

Open the file and search for keywords from the step description. The generator emits human descriptions as comments, so a grep on intent or noun words is usually productive:

```bash
grep -i "summary\|summari" notes-actions.cherri
grep -i "send\|message" imessage-actions.cherri
```

For each candidate action, check:

- **Signature** — required vs optional params (optional marked with `?`).
- **Param hint comments** — enum cases listed as `// - <param>: one of: A, B, C`, entity types as `// - <param>: entity ID for <Type>`.
- **Output type** — the `: text` / `: variable` suffix after the closing paren tells you what the action returns.
- **Identifier** — the single-quoted string (e.g. `'com.apple.Notes.CreateNoteLinkAction'`) is useful for matching against Apple documentation or `parse-app-intents` lookups.

## Step 5 — Compose the script

See the cherri-script skill for syntax. Key pattern:

```cherri
// 1. Stdlib category includes (single quotes, no extension)
#include 'actions/web'
#include 'actions/intelligence'
#include 'actions/sharing'

// 2. Generated library includes (double quotes, with .cherri extension)
#include "notes-actions.cherri"

// 3. The workflow
@url     = getCurrentURL()
@article = getArticle(@url)
@summary = generateSummary(@article)
// ... etc
```

Ordering matters: stdlib first, generated libraries second, workflow third.

## Step 6 — Compile-only, then execute

```bash
# Fast compile-only check. Always do this before a real run.
action-relay run script.cherri --compile-only

# If compile succeeds, execute.
action-relay run script.cherri [--input ...]
```

If compile fails, read the line/column and fix. If execution fails, see "Debugging workflow" in `references/commands.md`.

## Worked example — end to end

**User task:** *"Take the article I'm reading in Safari, make a PDF of it, save it without asking where, and open it in Books."*

### Decompose

1. Get current Safari URL.
2. Fetch/extract article.
3. Render to PDF.
4. Save without prompting.
5. Open in Books.

### Identify

1. `cherri --action=getCurrentURL` → stdlib `actions/web` has it.
2. `cherri --action=getArticle` → stdlib `actions/web` has it.
3. `cherri --action=makePDF` → stdlib `actions/pdf` has it.
4. `cherri --action=saveFile` → stdlib `actions/documents` has it (Finder action, no scripting toggle needed).
5. `cherri --action=openFile` → stdlib `actions/documents` has it. On macOS, it opens the file in its LaunchServices default handler; if Books is the default for PDFs, it'll land in Books. If not, pick a different approach (shell + `open -a Books`, which needs the scripting toggle).

No `action-relay generate` needed — every step is stdlib. This is the happy path.

### Compose

```cherri
#include 'actions/web'
#include 'actions/pdf'
#include 'actions/documents'

@url     = getCurrentURL()
@article = getArticle(@url)
@pdf     = makePDF(@article, true)
saveFile("Shortcuts/safari-article.pdf", @pdf, true)
openFile(@pdf, false)
```

### Compile + run

```bash
action-relay run safari-to-books.cherri --compile-only
action-relay run safari-to-books.cherri
```

### Verify

- `find ~/Library/Mobile\ Documents -name safari-article.pdf` — the save landed at `~/Library/Mobile Documents/iCloud~is~workflow~my~workflows/Documents/Shortcuts/safari-article.pdf`.
- `plutil -convert xml1 -o - ~/Library/Containers/com.apple.BKAgentService/Data/Documents/iBooks/Books/Books.plist | grep -A1 InsertionDate` shows the import.

## Common failure modes

- **"Invalid value 'foo' (text) for argument 'X' (variable)"** — occurs when a literal is passed where Cherri expects a `variable` type. Declare a variable first: `@x = text("foo"); action(@x)`.
- **Entity parameter disambiguation prompt** — the app's `EntityQuery` didn't return a default. Either close extra instances (e.g. leave only one terminal open) or pass an explicit entity reference via a prior query action.
- **"this action is a scripting action and your Shortcuts security settings don't allow you to run scripting actions"** — occurs when `runShellScript` (or similar) is called but the macOS Shortcuts scripting toggle is off. Either enable it (Shortcuts.app → Settings → Advanced → Allow Running Scripts) or rewrite using Finder actions (`saveFile` / `openFile`).
- **Empty output despite successful run** — the last action returned nothing. Append `show(...)` or a `text(...)` call to force an explicit return.
- **"Action 'X()' requires include: #include 'actions/Y'"** — the compiler names the missing include exactly. Add it to the top of the file.
- **Action not found during `--action=<name>`** — try the category docs (`--docs=web`, etc.) or a different spelling. Cherri's fuzzy matcher returns close names; use those as hints.
