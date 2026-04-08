# Cherri Standard Library Index

Fast lookup table for Cherri standard library actions. Find what you need here, then open the matching reference file for full signatures, enum values, and examples.

## Category guide

| Category | Reference file |
|---|---|
| core (text, math, basic, scripting, builtin) | references/stdlib-core.md |
| data/IO (documents, pdf, images, photos, media, web, network) | references/stdlib-data.md |
| system (device, settings, location, contacts, calendar, macos-only, sharing, shortcuts, intelligence, music, translation, a11y, crypto) | references/stdlib-system.md |

Note: stdlib functions (from `#include 'stdlib'`) like `chooseFromVCard` and `runJS` are listed under the "stdlib functions" section at the bottom.

---

## basic

Automatically included — no `#include` needed.

| Action | What it does |
|---|---|
| `comment(text)` | Add an explicit comment |
| `count(input, type)` | Count items/chars/words/sentences/lines |
| `getObjectOfClass(class, from)` | Get object of class from variable |
| `typeOf(input)` | Get the type of input |
| `nothing()` | Clear current output |
| `number(number)` | Create a number value |
| `stop()` | Stop the shortcut |
| `wait(seconds)` | Wait N seconds |
| `waitToReturn()` | Wait for user to return to Shortcuts |
| `alert(alert, title)` | Show alert with OK button |
| `prompt(prompt, inputType, defaultValue, multiline)` | Ask user for input |
| `confirm(alert, title)` | Show OK/cancel alert (cancel stops) |
| `showNotification(body, title, playSound, attachment)` | Show custom notification |
| `contentGraph(input)` | Display input as content graph |
| `mustOutput(output, response)` | Output or fall back to response |
| `outputOrClipboard(output)` | Output or copy to clipboard |
| `quicklook(input)` | Preview input in Quick Look |
| `show(input)` | Show result |
| `output(output)` | Stop and output |
| `search(query, limit, resultType)` | Search / Spotlight |

## text

`#include 'actions/text'`

| Action | What it does |
|---|---|
| `define(word)` | Look up word definition |
| `listen(stopListening, language)` | Dictation — speech to text |
| `getEmojiName(emoji)` | Get name of emoji |
| `getText(input)` | Get text from input |
| `getTextFromImage(image)` | OCR text from image |
| `makeSpokenAudio(text, rate, pitch)` | Generate TTS audio |
| `speak(prompt, waitUntilFinished, language)` | Speak text aloud |
| `transcribeText(audio)` | Transcribe audio to text |
| `getMatchGroup(matches, index)` | Get regex match group at index |
| `getMatchGroups(matches)` | Get all regex match groups |
| `matchText(regexPattern, text, caseSensitive)` | Regex match |
| `getRichTextFromMarkdown(markdown)` | Markdown to rich text |
| `makeHTML(input, makeFullDocument)` | Rich text to HTML |
| `makeMarkdown(richText)` | Rich text to Markdown |
| `getRichTextFromHTML(html)` | HTML to rich text |
| `alternatingCase(text)` | aLtErNaTiNg case |
| `capitalize(text)` | Sentence case |
| `capitalizeAll(text)` | Capitalize every word |
| `containsText(subject, text, caseSensitive)` | Check if text contains substring |
| `correctSpelling(text)` | Spell-correct text |
| `joinText(text, glue)` | Join array into string |
| `lowercase(text)` | To lowercase |
| `replaceText(find, replacement, subject, caseSensitive, regExp)` | Find-and-replace |
| `splitText(text, separator)` | Split string into array |
| `titleCase(text)` | Title Case |
| `trimWhitespace(text)` | Trim leading/trailing whitespace |
| `uppercase(text)` | To uppercase |

## math

`#include 'actions/math'`

| Action | What it does |
|---|---|
| `calculate(operation, operandOne, operandTwo)` | x^2, sin, log, sqrt, abs, etc. |
| `statistic(operation, input)` | Avg/min/max/sum/median/stddev |
| `round(number, roundTo)` | Round to place |
| `floor(number, roundTo)` | Round down to place |
| `ceil(number, roundTo)` | Round up to place |

## scripting

`#include 'actions/scripting'`

| Action | What it does |
|---|---|
| `hideApp(appID)` | Hide an app |
| `hideAllApps(...except)` | Hide all apps with exceptions |
| `killAllApps(...except)` | Force-quit all apps |
| `killApp(appID)` | Force-quit an app |
| `openApp(appID)` | Open an app |
| `quitAllApps(...except)` | Quit all apps with exceptions |
| `quitApp(appID)` | Quit an app |
| `splitApps(firstAppID, secondAppID, ratio)` | Split-screen two apps |
| `getDictionary(input)` | Parse dictionary from input |
| `getKeys(dictionary)` | Get dict keys |
| `getValue(dictionary, key)` | Get dict value by key |
| `getValues(dictionary)` | Get dict values |
| `setValue(dictionary, key, value)` | Set dict key to value |
| `getName(item)` | Get name of item |
| `setName(item, name, includeFileExtension)` | Set name of item |
| `chooseFromList(list, prompt, selectMultiple, selectAll)` | User picks from list |
| `getFirstItem(list)` | First item in list |
| `getLastItem(list)` | Last item in list |
| `getListItem(list, index)` | Item at index (1-based) |
| `getListItems(list, start, end)` | Slice of list |
| `getRandomItem(list)` | Random item from list |
| `list(...listItem)` | Create a list |
| `convertMeasurement(measurement, unitType, unit)` | Convert units |
| `measurement(magnitude, unitType, unit)` | Create measurement value |
| `formatNumber(number, decimalPlaces)` | Format number decimals |
| `getNumbers(input)` | Extract numbers from input |
| `randomNumber(min, max)` | Random int in range |
| `searchPasswords(query)` | Search Passwords app |
| `dismissSiri()` | Dismiss Siri |

## builtin

Compiler built-ins — no include needed.

| Action | What it does |
|---|---|
| `containsText(subject, text, caseSensitive)` | Check substring via Match Text |
| `embedFile(filePath)` | Base64-embed file at compile time |
| `makeVCard(...)` | Build vCard text (see vcards docs) |
| raw action | Use full action identifiers directly |

---

## documents

`#include 'actions/documents'`

| Action | What it does |
|---|---|
| `convertToUSDZ(file)` | Convert to USDZ 3D format |
| `extractArchive(file)` | Extract zip/tar/etc. |
| `makeArchive(files, format, name)` | Create archive |
| `addToBooks(input)` | Add PDF/epub to Books |
| `markup(document)` | Open in markup editor |
| `appendToFile(filePath, text)` | Append text to file |
| `createFolder(path)` | Create folder |
| `deleteFiles(input, immediately)` | Delete files |
| `fileSize(file, format)` | Get file size |
| `filterFiles(files, limit, sortBy, orderBy)` | Filter/sort files |
| `getFile(path, errorIfNotFound)` | Get file in Shortcuts folder |
| `getFileDetail(file, detail)` | Get file metadata |
| `getFileFromFolder(folder, path, errorIfNotFound)` | Get file from folder |
| `getFileLink(file)` | Get file link |
| `getFolderContents(folder, recursive)` | List folder contents |
| `getParentDirectory(input)` | Parent directory |
| `getSelectedFiles()` | Currently selected files |
| `labelFile(file, color)` | Set Finder color label |
| `openFile(file, askWhenRun)` | Open a file |
| `prependToFile(filePath, text)` | Prepend text to file |
| `rename(file, newName)` | Rename file |
| `reveal(files)` | Reveal in Finder |
| `saveFile(path, content, overwrite)` | Save to path |
| `saveFilePrompt(file, overwrite)` | Prompt user save location |
| `selectFile(selectMultiple)` | User picks file(s) |
| `selectFolder(selectMultiple)` | User picks folder(s) |
| `appendNote(note, input)` | Append to Notes note |
| `openNote(note)` | Open note in Notes |
| `showQuickNote()` | Show quick note |
| `print(input)` | Send to printer |
| `makeQRCode(input, errorCorrection, foregroundColor, backgroundColor)` | Generate QR code |

## pdf

`#include 'actions/pdf'`

| Action | What it does |
|---|---|
| `getPDFText(pdfFile, richText, combinePages, headerText, footerText)` | Extract PDF text |
| `makeImageFromPDFPage(pdf, colorSpace, pageResolution)` | Render PDF page to image |
| `makePDF(input, includeMargin, mergeBehavior)` | Make PDF from input |
| `optimizePDF(pdfFile)` | Compress PDF |
| `splitPDF(pdf)` | Split PDF into pages |

## images

`#include 'actions/images'`

| Action | What it does |
|---|---|
| `addToGIF(image, gif, delay, autoSize, width, height)` | Add frame to GIF |
| `getImageFrames(image)` | Get frames from GIF |
| `makeGIF(input, delay, loops, width, height)` | Make GIF from input |
| `makeVideoFromGIF(gif, loops)` | Convert GIF to video |
| `combineImages(images, mode, spacing)` | Combine vertically/grid |
| `convertImage(image, format, quality, preserveMetadata)` | Convert image format |
| `convertToJPEG(image, compressionQuality, preserveMetadata)` | Convert to JPEG |
| `cropImage(image, width, height, position, customPositionX, customPositionY)` | Crop image |
| `customImageMask(image, customMaskImage)` | Mask with image |
| `customImageOverlay(image, overlayImage, ...)` | Custom overlay |
| `extractImageText(image)` | OCR from image |
| `flipImage(image, direction)` | Flip horizontal/vertical |
| `getImageDetail(image, detail)` | Get image metadata |
| `getImages(input)` | Detect images in input |
| `makeImageFromRichText(pdf, width, height)` | Rich text to image |
| `maskImage(image, type, radius)` | Mask rounded/ellipse/icon |
| `overlayImage(image, overlayImage)` | Overlay one image |
| `removeBackground(image, crop)` | Remove image background |
| `resizeImage(image, width, height)` | Resize image |
| `resizeImageByLongestEdge(image, length)` | Resize by longest edge |
| `resizeImageByPercent(image, percentage)` | Resize by percentage |
| `rotateMedia(media, degrees)` | Rotate image/video |
| `stripImageMetadata(image)` | Strip EXIF metadata |

## photos

`#include 'actions/photos'`

| Action | What it does |
|---|---|
| `createAlbum(name, images)` | Create Photos album |
| `deletePhotos(photos)` | Delete photos |
| `getLastImport()` | Get last import batch |
| `getLatestBursts(count)` | Get latest burst photos |
| `getLatestLivePhotos(count)` | Get latest live photos |
| `getLatestPhotos(count, includeScreenshots)` | Get latest photos |
| `getLatestScreenshots(count)` | Get latest screenshots |
| `getLatestVideos(count)` | Get latest videos |
| `removeFromAlbum(photo, album)` | Remove from album |
| `renameAlbum(album, newTitle)` | Rename album |
| `savePhoto(image, album)` | Save photo to album |
| `searchPhotos(criteria)` | Search photo library |
| `selectPhotos(selectMultiple)` | User picks photos |

## media

`#include 'actions/media'`

| Action | What it does |
|---|---|
| `searchAppStore(query)` | Search App Store |
| `showIniTunes(product)` | Show in iTunes |
| `takeScreenshot(mainMonitorOnly)` | Take screenshot |
| `encodeAudio(audio, format, speed)` | Encode audio (M4A/AIFF) |
| `playSound(input)` | Play audio |
| `recordAudio(quality, start)` | Prompt user to record audio |
| `takeVideo(camera, quality, recordingStart)` | Prompt user to record video |
| `takePhoto(count, showPreview)` | Prompt user to take photo |
| `setMetadata(media, artwork, title, artist, album, genre, year)` | Set media metadata |
| `stripMediaMetadata(media)` | Strip media metadata |
| `getPodcastDetail(podcast, detail)` | Get podcast detail |
| `getPodcasts()` | Get user's podcasts |
| `playPodcast(podcast)` | Play podcast |
| `searchPodcasts(query)` | Search podcasts |
| `getShazamDetail(input, detail)` | Get Shazam result detail |
| `startShazam(show, showError)` | Recognize song via Shazam |
| `encodeVideo(video, size, speed, preserveTransparency)` | Encode video |
| `trimVideo(video)` | Prompt user to trim video |
| `searchVoiceMemos(search)` | Search voice memos |

## web

`#include 'actions/web'`

| Action | What it does |
|---|---|
| `openCustomXCallbackURL(url, successKey, cancelKey, errorKey, successURL)` | Custom x-callback URL |
| `getArticle(webpage)` | Get article from webpage |
| `getArticleDetail(article, detail)` | Get article detail |
| `getGifs(query, gifs)` | Get Giphy GIFs |
| `searchGiphy(query)` | Search Giphy |
| `downloadURL(url, headers)` | HTTP GET / download URL |
| `fileRequest(url, method, body, headers)` | Multipart file request |
| `formRequest(url, method, body, headers)` | Form-encoded request |
| `jsonRequest(url, method, body, headers)` | JSON HTTP request |
| `getRSS(items, url)` | Get RSS feed items |
| `getRSSFeeds(urls)` | Get multiple RSS feeds |
| `addToReadingList(...url)` | Add to Safari Reading List |
| `getCurrentURL()` | Current Safari URL |
| `getWebpageContents(url)` | Fetch webpage contents |
| `getWebPageDetail(webpage, detail)` | Get webpage detail |
| `runJavaScriptOnWebpage(javascript)` | Run JS on current Safari page |
| `searchWeb(engine, query)` | Search web by engine |
| `showWebpage(url, useReader)` | Show URL in Safari |
| `expandURL(url)` | Expand short URL |
| `getURLDetail(url, detail)` | Parse URL components |
| `getURLHeaders(url)` | Get HTTP headers of URL |
| `getURLs(input)` | Extract URLs from input |
| `openURL(url)` | Open URL in default browser |
| `openXCallbackURL(url)` | Open x-callback URL |
| `url(...url)` | Create URL value |
| `urlDecode(input)` | URL decode |
| `urlEncode(input)` | URL encode |

## network

`#include 'actions/network'`

| Action | What it does |
|---|---|
| `getExternalIP(type)` | Get external IP (IPv4/v6) |
| `getLocalIP(type)` | Get local IP |
| `isOnline()` | Check if online |
| `connectToServer(url)` | Connect to file server |
| `runSSHScript(script, input, host, port, user, authType, password)` | Run SSH script |
| `getCellularDetail(detail)` | Get cellular info |
| `getWifiDetail(detail)` | Get WiFi info |

---

## device

`#include 'actions/device'`

| Action | What it does |
|---|---|
| `getDeviceDetail(detail)` | Name/model/version/screen/volume |
| `getOnScreenContent()` | Capture on-screen content |
| `getOrientation()` | Current device orientation |
| `lockScreen()` | Lock device screen |
| `reboot()` | Reboot device |
| `setAirplaneMode(status)` | Set airplane mode |
| `shutdown()` | Power off device |
| `toggleAirplaneMode()` | Toggle airplane mode |
| `vibrate()` | Haptic vibrate |
| `connectedToCharger()` | Charger connected? |
| `getBatteryLevel()` | Battery level |
| `isCharging()` | Currently charging? |

## settings

`#include 'actions/settings'`

| Action | What it does |
|---|---|
| `setStageManager(status, showDock, showRecentApps)` | Set Stage Manager |
| `toggleStageManager(showDock, showRecentApps)` | Toggle Stage Manager |
| `darkMode()` | Set dark appearance |
| `lightMode()` | Set light appearance |
| `toggleAppearance()` | Toggle dark/light |
| `setBrightness(brightness)` | Set screen brightness |
| `setVolume(volume)` | Set volume |
| `setNightShift(status)` | Set Night Shift |
| `setTrueTone(status)` | Set True Tone |
| `toggleNightShift()` | Toggle Night Shift |
| `toggleTrueTone()` | Toggle True Tone |
| `getFocusMode()` | Current focus mode |
| `setFocusMode(focusMode, until, time, event)` | Set focus mode |
| `toggleDND()` | Toggle Do Not Disturb |
| `toggleFocusMode(focusMode)` | Toggle focus mode |
| `DNDOff()` | Turn off DND |
| `DNDOn()` | Turn on DND |
| `getWallpaper()` | Get current wallpaper |
| `getAllWallpapers()` | Get all wallpapers |
| `setWallpaper(input)` | Set wallpaper |
| `setBluetooth(status)` | Set Bluetooth |
| `setCellularData(status)` | Set cellular data |
| `setWifi(status)` | Set WiFi |
| `toggleBluetooth()` | Toggle Bluetooth |
| `toggleCellularData()` | Toggle cellular data |
| `toggleWifi()` | Toggle WiFi |

## location

`#include 'actions/location'`

| Action | What it does |
|---|---|
| `getCurrentLocation()` | Current user location |
| `getLocationDetail(location, detail)` | Get location detail |
| `getAddresses(input)` | Extract addresses |
| `streetAddress(line1, line2, city, state, country, zip)` | Create address value |
| `getHalfwayPoint(firstLocation, secondLocation)` | Halfway between two locations |
| `getMapsLink(location)` | Get Maps link |
| `openInMaps(location)` | Open in Maps |
| `addWeatherLocation(location)` | Add location to Weather |
| `getCurrentWeather(location)` | Current weather |
| `getWeatherDetail(weather, detail)` | Weather detail |
| `getWeatherForecast(type, location)` | Daily/hourly forecast |
| `removeWeatherLocation(location)` | Remove from Weather |

## contacts

`#include 'actions/contacts'`

| Action | What it does |
|---|---|
| `newContact(firstName, lastName, phone, email, company, notes, prompt)` | Create new contact |
| `filterContacts(contacts, sortBy, sortOrder, limit)` | Filter contacts |
| `getContacts(input)` | Get contacts from input |
| `getContactDetail(contact, detail)` | Get contact detail |
| `removeContactDetail(contact, detail)` | Remove contact detail |
| `selectContact(multiple)` | User picks contact(s) |
| `updateContact(contact, detail, value)` | Update contact detail |
| `emailAddress(...email)` | Create email address value |
| `getEmails(input)` | Extract emails |
| `selectEmailAddress()` | User picks email |
| `call(contact)` | Call contact |
| `facetimeCall(contact, type)` | FaceTime audio/video |
| `getPhoneNumbers(input)` | Extract phone numbers |
| `phoneNumber(...number)` | Create phone number value |
| `selectPhoneNumber()` | User picks phone number |

## calendar

`#include 'actions/calendar'`

| Action | What it does |
|---|---|
| `createAlarm(name, time, allowsSnooze, repeatWeekdays)` | Create alarm |
| `deleteAlarm(alarm)` | Delete alarm |
| `getAlarms()` | Get all alarms |
| `toggleAlarm(alarm, showWhenRun)` | Toggle alarm |
| `turnOffAlarm(alarm, showWhenRun)` | Turn off alarm |
| `turnOnAlarm(alarm, showWhenRun)` | Turn on alarm |
| `addCalendar(name)` | Create calendar |
| `editEvent(event, detail, newValue)` | Edit event detail |
| `getEventDetail(event, detail)` | Get event detail |
| `showInCalendar(event)` | Show event in Calendar |
| `removeEvents(events, includeFutureEvents)` | Remove events |
| `adjustDate(date, operation, (qty)unit)` | Add/subtract/start-of |
| `currentDate()` | Current date |
| `date(date)` | Create date value |
| `getDates(input)` | Extract dates |
| `getHolidayDate(holiday, occurrenceMode, forYear)` | Get holiday date |
| `formatDate(date, dateFormat, customDateFormat)` | Format date |
| `formatTime(time, timeFormat)` | Format time |
| `formatTimestamp(date, dateFormat, timeFormat, customDateFormat)` | Format timestamp |
| `addQuickReminder()` | Add quick reminder |
| `openRemindersList(list)` | Open Reminders list |
| `removeReminders(reminders)` | Remove reminders |
| `startTimer((qty)duration)` | Create timer |

## macos-only

`#include 'actions/mac'`

| Action | What it does |
|---|---|
| `getApps()` | Get installed apps |
| `makeDiskImage(name, contents, encrypt)` | Create disk image |
| `makeSizedDiskImage(name, contents, size, encrypt)` | Create sized disk image |
| `takeInteractiveScreenshot(selection)` | Interactive screenshot |
| `displaySleep()` | Sleep display only |
| `sleep()` | Sleep Mac |
| `startScreensaver()` | Start screensaver |
| `runAppleScript(input, script)` | Run AppleScript |
| `runJSAutomation(input, script)` | Run JXA script |
| `runShellScript(script, input, shell, inputMode)` | Run shell script |
| `getWindows(sortBy, orderBy, limit)` | Get windows |
| `moveWindow(window, position, bringToFront)` | Move window |
| `resizeWindow(window, configuration)` | Resize window |

## sharing

`#include 'actions/sharing'`

| Action | What it does |
|---|---|
| `share(input)` | Share via system sheet |
| `airdrop(input)` | AirDrop input |
| `setAirdropReceiving(state)` | Set AirDrop receiving |
| `getClipboard()` | Get clipboard contents |
| `setClipboard(value, local, expire)` | Set clipboard |
| `findConversation(search)` | Find SMS/iMessage convo |
| `findEmail(search)` | Find email |
| `findMessage(search)` | Find SMS/iMessage |
| `sendEmail(contact, from, subject, body, prompt, draft)` | Send email |
| `sendMessage(contact, message, prompt)` | Send SMS/iMessage |

## shortcuts

`#include 'actions/shortcuts'`

| Action | What it does |
|---|---|
| `createShortcutLink(shortcut)` | Create link to shortcut |
| `getShortcutDetail(shortcut, detail)` | Get shortcut detail |
| `getShortcuts()` | Get all shortcuts |
| `makeShortcut(name, open)` | Create shortcut |
| `openShortcut(shortcutName)` | Open in Shortcuts app |
| `runSelf(output)` | Run current shortcut |
| `run(shortcutName, input)` | Run named shortcut |
| `searchShortcuts(query)` | Search shortcuts |

## intelligence

`#include 'actions/intelligence'`

| Action | What it does |
|---|---|
| `generateImage(prompt, image, style, saveToPlayground)` | Image Playground generate |
| `askChatGPT(prompt, followUp, resultType)` | Ask ChatGPT |
| `askLLM(prompt, model, followUp, resultType)` | Ask specific LLM |
| `askDeviceLLM(prompt, followUp, resultType)` | Ask on-device LLM |
| `askCloudLLM(prompt, followUp, resultType)` | Ask Private Cloud Compute |
| `adjustTextTone(text, tone)` | Adjust text tone |
| `generateList(text)` | Make list from text |
| `generateTable(text)` | Make table from text |
| `generateProofread(text)` | Proofread text |
| `generateRewrite(text)` | Rewrite text |
| `generateSummary(text)` | Summarize text |
| `generateKeyPoints(text)` | Summarize key points |

## music

`#include 'actions/music'`

| Action | What it does |
|---|---|
| `addToMusic(songs)` | Add to library |
| `getCurrentSong()` | Currently playing song |
| `getMusicDetail(music, detail)` | Get song detail |
| `playMusic(music, shuffle, repeat)` | Play music |
| `selectMusic(selectMultiple)` | User picks music |
| `clearUpNext()` | Clear queue |
| `pause()` | Pause playback |
| `play()` | Play playback |
| `playNext(music)` | Add to next in queue |
| `playLater(music)` | Add to end of queue |
| `seek(magnitude, duration, behavior)` | Seek playback |
| `skipBack()` | Previous song |
| `skipFwd()` | Next song |
| `togglePlayPause()` | Toggle play/pause |
| `addToPlaylist(playlistName, songs)` | Add songs to playlist |
| `getPlaylistSongs(playlistName)` | Get playlist songs |

## translation

`#include 'actions/translation'`

| Action | What it does |
|---|---|
| `detectLanguage(input)` | Detect language of text |
| `translate(text, to, from)` | Translate text |

## a11y

`#include 'actions/a11y'`

| Action | What it does |
|---|---|
| `setAutoAnswerCalls(status)` | Set auto-answer calls |
| `setBackgroundSound(sound)` | Set background sound |
| `setBackgroundSoundsVolume(volume)` | Set background sounds volume |
| `setBackgroundSounds(status)` | Set background sounds |
| `setMediaBackgroundSounds(status)` | Set media background sounds |
| `setSwitchControl(status)` | Set Switch Control |
| `toggleAutoAnswerCalls()` | Toggle auto-answer calls |
| `toggleBackgroundSounds()` | Toggle background sounds |
| `toggleMediaBackgroundSounds()` | Toggle media background sounds |
| `toggleSwitchControl()` | Toggle Switch Control |
| `setClosedCaptionsSDH(status)` | Set closed captions SDH |
| `setLEDFlash(status)` | Set LED flash |
| `setLeftRightBalance(status, value)` | Set left-right balance |
| `setLiveCaptions(status)` | Set live captions |
| `setMonoAudio(status)` | Set mono audio |
| `setSoundRecognition(operation)` | Set sound recognition |
| `toggleClosedCaptionsSDH()` | Toggle closed captions SDH |
| `toggleLEDFlash()` | Toggle LED flash |
| `toggleLeftRightBalance(value)` | Toggle left-right balance |
| `toggleLiveCaptions()` | Toggle live captions |
| `toggleMonoAudio()` | Toggle mono audio |
| `magnifierDescribe()` | Describe This (magnifier) |
| `magnifierReader()` | Open Reader (magnifier) |
| `magnifierPointAndSpeak()` | Point & Speak (magnifier) |
| `setClassicInvert(status)` | Set classic invert |
| `setColorFilters(status)` | Set color filters |
| `setReduceMotion(status)` | Set reduce motion |
| `setReduceTransparency(status)` | Set reduce transparency |
| `setSmartInvert(status)` | Set smart invert |
| `setTextSize(size)` | Set system text size |
| `setVoiceControl(status)` | Set Voice Control |
| `setWhitePoint(status)` | Set white point |
| `setZoom(status)` | Set zoom |
| `toggleClassicInvert()` | Toggle classic invert |
| `toggleColorFilters()` | Toggle color filters |
| `toggleReduceMotion()` | Toggle reduce motion |
| `toggleReduceTransparency()` | Toggle reduce transparency |
| `toggleSmartInvert()` | Toggle smart invert |
| `toggleVoiceControl()` | Toggle Voice Control |
| `toggleWhitePoint()` | Toggle white point |
| `toggleZoom()` | Toggle zoom |

## crypto

`#include 'actions/crypto'`

| Action | What it does |
|---|---|
| `base64Decode(input)` | Base64 decode |
| `base64Encode(encodeInput)` | Base64 encode |
| `hash(input, type)` | Hash (MD5/SHA1/SHA256/SHA512) |

---

## stdlib functions

`#include 'stdlib'` — Cherri-level helper functions (not raw actions).

| Function | What it does |
|---|---|
| `chooseFromVCard(items, prompt)` | Prompt user to pick from vCards |
| `runJS(script)` | Run JavaScript and return output |
