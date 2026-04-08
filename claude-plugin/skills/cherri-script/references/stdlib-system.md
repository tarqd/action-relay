# Cherri Stdlib: System & Integration Actions

This reference documents Cherri standard library actions for system, OS, and app integration. Every action requires the corresponding `#include` line at the top of your script.

## Device

```cherri
#include 'actions/device'
```

### getDeviceDetail

```cherri
enum deviceDetail {
    'Device Name',
    'Device Hostname',
    'Device Model',
    'Device Is Watch',
    'System Version',
    'Screen Width',
    'Screen Height',
    'Current Volume',
    'Current Brightness',
    'Current Appearance',
}

getDeviceDetail(deviceDetail detail)
```

Get a detail about the current device.

### getOnScreenContent

```cherri
getOnScreenContent()
```

Get the content currently on-screen.

### getOrientation

```cherri
getOrientation(): text
```

Get the current orientation of the device.

### lockScreen

```cherri
lockScreen()
```

Lock the device screen.

### reboot

```cherri
reboot()
```

Power off the device, then power it on again.

### setAirplaneMode

```cherri
setAirplaneMode(bool status)
```

### shutdown

```cherri
shutdown()
```

Power off the device.

### toggleAirplaneMode

```cherri
toggleAirplaneMode()
```

### vibrate

```cherri
vibrate()
```

Vibrate the device. Only applies to Apple devices with a haptic engine (no-op on Mac).

### connectedToCharger

```cherri
connectedToCharger(): bool
```

Determines if the device is currently connected to a charger.

### getBatteryLevel

```cherri
getBatteryLevel()
```

Get the current level of charge of the device battery.

### isCharging

```cherri
isCharging(): bool
```

Determines if the device is currently charging.

## Settings

```cherri
#include 'actions/settings'
```

### setStageManager

```cherri
setStageManager(bool status, bool ?showDock = true, bool ?showRecentApps = true)
```

### toggleStageManager

```cherri
toggleStageManager(bool ?showDock = true, bool ?showRecentApps = true)
```

### darkMode

```cherri
darkMode()
```

Set appearance to Dark.

### lightMode

```cherri
lightMode()
```

Set appearance to Light.

### toggleAppearance

```cherri
toggleAppearance()
```

### setBrightness

```cherri
setBrightness(float brightness)
```

Value is a float (typically 0.0–1.0).

### setVolume

```cherri
setVolume(float volume)
```

Value is a float (typically 0.0–1.0).

### setNightShift

```cherri
setNightShift(bool status)
```

### setTrueTone

```cherri
setTrueTone(bool status)
```

### toggleNightShift

```cherri
toggleNightShift()
```

### toggleTrueTone

```cherri
toggleTrueTone()
```

### getFocusMode

```cherri
getFocusMode()
```

Get the current Focus Mode.

### setFocusMode

```cherri
enum focusModes {
    'Do Not Disturb',
    'Personal',
    'Work',
    'Sleep',
    'Driving',
}

enum focusUntil {
    'Turned Off',
    'Time',
    'I Leave',
    'Event Ends',
}

setFocusMode(focusModes ?focusMode = "Do Not Disturb", focusUntil ?until = "Turned Off", text ?time, variable ?event)
```

Set a default focus mode on or off. Supply `time` or `event` when using the corresponding `until` option.

### toggleDND

```cherri
toggleDND()
```

### toggleFocusMode

```cherri
enum focusModes {
    'Do Not Disturb',
    'Personal',
    'Work',
    'Sleep',
    'Driving',
}

toggleFocusMode(focusModes ?focusMode = "Do Not Disturb")
```

### DNDOff

```cherri
DNDOff()
```

### DNDOn

```cherri
DNDOn()
```

### getWallpaper

```cherri
getWallpaper()
```

Get current device wallpaper.

### getAllWallpapers

```cherri
getAllWallpapers(): array
```

Get all device wallpapers.

### setWallpaper

```cherri
setWallpaper(variable input)
```

Set the device wallpaper to `input` (image).

### setBluetooth

```cherri
setBluetooth(bool status)
```

### setCellularData

```cherri
setCellularData(bool status)
```

### setWifi

```cherri
setWifi(bool status)
```

### toggleBluetooth

```cherri
toggleBluetooth()
```

### toggleCellularData

```cherri
toggleCellularData()
```

### toggleWifi

```cherri
toggleWifi()
```

## Location

```cherri
#include 'actions/location'
```

### getCurrentLocation

```cherri
getCurrentLocation()
```

Get current user location. Requires location permission.

### getLocationDetail

```cherri
enum locationDetail {
    'Name',
    'URL',
    'Label',
    'Phone Number',
    'Region',
    'ZIP Code',
    'State',
    'City',
    'Street',
    'Altitude',
    'Longitude',
    'Latitude',
}

getLocationDetail(variable location, locationDetail detail)
```

### getAddresses

```cherri
getAddresses(variable input)
```

Extract addresses from `input`.

### streetAddress

```cherri
streetAddress(text addressLine2, text addressLine2, text city, text state, text country, number zipCode)
```

Create a location value with an address. (Note: upstream docs name two params `addressLine2`; the first is effectively line 1.)

### getHalfwayPoint

```cherri
getHalfwayPoint(variable firstLocation, variable secondLocation)
```

Get the halfway point between two locations.

### getMapsLink

```cherri
getMapsLink(variable location)
```

### openInMaps

```cherri
openInMaps(variable location)
```

### addWeatherLocation

```cherri
addWeatherLocation(variable location)
```

Add a location to the Weather app.

### getCurrentWeather

```cherri
getCurrentWeather(text ?location = "Current Location")
```

### getWeatherDetail

```cherri
enum weatherDetail {
    'Name',
    'Air Pollutants',
    'Air Quality Category',
    'Air Quality Index',
    'Sunset Time',
    'Sunrise Time',
    'UV Index',
    'Wind Direction',
    'Wind Speed',
    'Precipitation Chance',
    'Precipitation Amount',
    'Pressure',
    'Humidity',
    'Dewpoint',
    'Visibility',
    'Condition',
    'Feels Like',
    'Low',
    'High',
    'Temperature',
    'Location',
    'Date',
}

getWeatherDetail(variable weather, weatherDetail detail)
```

### getWeatherForecast

```cherri
enum weatherForecastTypes {
    'Daily',
    'Hourly',
}

getWeatherForecast(weatherForecastTypes ?type = "Daily", text ?location = "Current Location")
```

### removeWeatherLocation

```cherri
removeWeatherLocation(variable location)
```

## Contacts

```cherri
#include 'actions/contacts'
```

Requires Contacts permission for most actions.

### newContact

```cherri
newContact(text firstName, text lastName, text phoneNumber, text emailAddress, text company, text notes, bool ?prompt = false)
```

Create a new contact. When `prompt` is true the user confirms before saving.

### filterContacts

```cherri
enum contactDetail {
    'First Name', 'Middle Name', 'Last Name', 'Birthday',
    'Prefix', 'Suffix', 'Nickname',
    'Phonetic First Name', 'Phonetic Last Name', 'Phonetic Middle Name',
    'Company', 'Job Title', 'Department',
    'File Extension', 'Creation Date', 'File Path', 'Last Modified Date',
    'Name', 'Random',
}

enum abcSortOrder {
    'A to Z',
    'Z to A',
}

filterContacts(variable contacts, contactDetail ?sortBy, abcSortOrder ?sortOrder = "A to Z", number ?limit)
```

### getContacts

```cherri
getContacts(variable input): array
```

Extract contacts from input.

### getContactDetail

```cherri
enum contactDetail {
    'First Name', 'Middle Name', 'Last Name', 'Birthday',
    'Prefix', 'Suffix', 'Nickname',
    'Phonetic First Name', 'Phonetic Last Name', 'Phonetic Middle Name',
    'Company', 'Job Title', 'Department',
    'File Extension', 'Creation Date', 'File Path', 'Last Modified Date',
    'Name', 'Random',
}

getContactDetail(variable contact, contactDetail detail)
```

### removeContactDetail

```cherri
enum contactDetails {
}

removeContactDetail(variable contact, contactDetails detail)
```

Remove a detail from a contact.

### selectContact

```cherri
selectContact(bool ?multiple = false)
```

Prompt the user to pick a contact (or multiple).

### updateContact

```cherri
updateContact(variable contact, contactDetail detail, text value)
```

### emailAddress

```cherri
emailAddress(text ...email)
```

Create an email address value. Accepts one or more email strings.

### getEmails

```cherri
getEmails(text input): array
```

### selectEmailAddress

```cherri
selectEmailAddress()
```

Prompt the user to select an email address from their contacts.

### call

```cherri
call(variable contact)
```

Call a contact.

### facetimeCall

```cherri
enum facetimeCallType {
    'Video',
    'Audio',
}

facetimeCall(variable contact, facetimeCallType ?type = "Video")
```

### getPhoneNumbers

```cherri
getPhoneNumbers(variable input): array
```

### phoneNumber

```cherri
phoneNumber(text ...number)
```

Create a phone number value.

### selectPhoneNumber

```cherri
selectPhoneNumber()
```

Prompt the user to pick a phone number from their contacts.

## Calendar

```cherri
#include 'actions/calendar'
```

Requires Calendar/Reminders permissions depending on action.

### createAlarm

```cherri
createAlarm(text name, text time, bool ?allowsSnooze = true, array ?repeatWeekdays)
```

`time` is a string like `"7:30 AM"`. `repeatWeekdays` is an array of weekday names.

### deleteAlarm

```cherri
deleteAlarm(variable alarm)
```

### getAlarms

```cherri
getAlarms()
```

Returns all alarms on the device.

### toggleAlarm

```cherri
toggleAlarm(variable alarm, bool ?showWhenRun = true)
```

### turnOffAlarm

```cherri
turnOffAlarm(variable alarm, bool ?showWhenRun = true)
```

### turnOnAlarm

```cherri
turnOnAlarm(variable alarm, bool ?showWhenRun = true)
```

### addCalendar

```cherri
addCalendar(text name)
```

Create a new calendar.

### editEvent

```cherri
enum editEventDetail {
    'Start Date', 'End Date', 'Is All Day', 'Location', 'Duration',
    'My Status', 'Attendees', 'URL', 'Title', 'Notes', 'Attachments',
}

editEvent(variable event, editEventDetail detail, text newValue)
```

### getEventDetail

```cherri
enum eventDetail {
    'Start Date', 'End Date', 'Is All Day', 'Calendar', 'Location',
    'Has Alarms', 'Duration', 'Is Canceled', 'My Status', 'Organizer',
    'Organizer Is Me', 'Attendees', 'Number of Attendees', 'URL',
    'Title', 'Notes', 'Attachments', 'File Size', 'File Extension',
    'Creation Date', 'File Path', 'Last Modified Date', 'Name',
}

getEventDetail(variable event, eventDetail detail)
```

### showInCalendar

```cherri
showInCalendar(variable event)
```

Show `event` in the Calendar app.

### removeEvents

```cherri
removeEvents(variable events, bool ?includeFutureEvents = false)
```

### adjustDate

```cherri
enum dateAdjustOperation {
    'Add',
    'Subtract',
    'Get Start of Minute',
    'Get Start of Hour',
    'Get Start of Day',
    'Get Start of Week',
    'Get Start of Month',
    'Get Start of Year',
}

enum dateUnit {
    'sec', 'min', 'hr', 'days', 'weeks', 'months', 'yr',
}

adjustDate(text date, dateAdjustOperation operation, #dateUnit (qty)?unit)
```

The `unit` argument uses Cherri's `qty` syntax, e.g. `qty(5, "days")`.

### currentDate

```cherri
currentDate()
```

### date

```cherri
date(text date)
```

Create a date value from a string, e.g. `"October 5, 2022"`.

### getDates

```cherri
getDates(variable input): array
```

### getHolidayDate

```cherri
enum holiday {
    'April Fools Day', 'Ash Wednesday', 'Christmas Day', 'Christmas Eve',
    'Cinco de Mayo', 'Columbus Day', 'Day of the Dead',
    'Daylight Saving Time', 'Daylight Saving Time End', 'Diwali',
    'Earth Day', 'Easter Sunday', 'Eid al-Adha', 'Eid al-Fitr',
    'Election Day', 'Fathers Day', 'First Night of Ramadan', 'Flag Day',
    'Good Friday', 'Groundhog Day', 'Halloween', 'Holi', 'Inauguration Day',
    'Independence Day', 'Indigenous Peoples Day', 'Juneteenth',
    'Martin Luther King Jr. Day', 'Memorial Day', 'Mothers Day',
    'New Years Day', 'New Years Eve', 'Palm Sunday', 'Presidents Day',
    'St. Patricks Day', 'Tax Day', 'Thanksgiving', 'Valentines Day',
    'Veterans Day', 'Workers Day',
}

enum eventOccurrenceMode {
    'Next Occurrence',
    'Specified Year',
}

enum holidayYear {
    '2023', '2024', '2025', '2026', '2027',
}

getHolidayDate(holiday holiday, eventOccurrenceMode ?occurrenceMode = "Next Occurrence", holidayYear ?forYear): text
```

### formatDate

```cherri
enum dateFormats {
    'None', 'Short', 'Medium', 'Long',
    'Relative', 'RFC 2822', 'ISO 8601', 'Custom',
}

formatDate(text date, dateFormats ?dateFormat = "Short", text ?customDateFormat)
```

Pass `customDateFormat` when `dateFormat = "Custom"` (Unicode date format pattern).

### formatTime

```cherri
enum timeFormats {
    'None', 'Short', 'Medium', 'Long', 'Relative',
}

formatTime(text time, timeFormats ?timeFormat = "Short")
```

### formatTimestamp

```cherri
enum dateFormats {
    'None', 'Short', 'Medium', 'Long',
    'Relative', 'RFC 2822', 'ISO 8601', 'Custom',
}

enum timeFormats {
    'None', 'Short', 'Medium', 'Long', 'Relative',
}

formatTimestamp(text date, dateFormats ?dateFormat = "Short", timeFormats ?timeFormat = "Short", text ?customDateFormat)
```

### addQuickReminder

```cherri
addQuickReminder()
```

Opens the quick reminder prompt.

### openRemindersList

```cherri
openRemindersList(variable list)
```

### removeReminders

```cherri
removeReminders(variable reminders)
```

### startTimer

```cherri
enum timerDuration {
    'hr', 'min', 'sec',
}

startTimer(#timerDuration (qty)?duration = qty(0, "min"))
```

Starts a new timer. Uses `qty` syntax, e.g. `qty(10, "min")`.

## Sharing

```cherri
#include 'actions/sharing'
```

### share

```cherri
share(variable input)
```

Present the system share sheet with `input`.

### airdrop

```cherri
airdrop(variable input)
```

Present the AirDrop picker for `input`.

### setAirdropReceiving

```cherri
enum airdropReceivingStates {
    'No One',
    'Contacts Only',
    'Everyone',
}

setAirdropReceiving(airdropReceivingStates ?state = "Everyone")
```

### getClipboard

```cherri
getClipboard()
```

### setClipboard

```cherri
setClipboard(variable value, bool ?local = false, text ?expire)
```

`local` disables universal clipboard sync. `expire` is a date/time string.

### findConversation

```cherri
findConversation(text search)
```

Find an SMS/iMessage conversation.

### findEmail

```cherri
findEmail(text search)
```

### findMessage

```cherri
findMessage(text search)
```

### sendEmail

```cherri
sendEmail(variable contact, text from, text subject, text body, bool ?prompt = true, bool ?draft = false)
```

### sendMessage

```cherri
sendMessage(variable contact, text message, bool ?prompt = true)
```

## Shortcuts

```cherri
#include 'actions/shortcuts'
```

### createShortcutLink

```cherri
createShortcutLink(variable shortcut)
```

### getShortcutDetail

```cherri
enum shortcutDetail {
    'Folder', 'Icon', 'Action Count',
    'File Size', 'File Extension Creation Date',
    'File Path', 'Last Modified Date', 'Name',
}

getShortcutDetail(variable shortcut, shortcutDetail detail)
```

### getShortcuts

```cherri
getShortcuts(): array
```

Get all Shortcuts on the device.

### makeShortcut

```cherri
makeShortcut(text name, bool ?open = true)
```

Create a new shortcut.

### openShortcut

```cherri
openShortcut(text shortcutName)
```

Open a shortcut in the Shortcuts app (does not run it).

### runSelf

```cherri
runSelf(variable output)
```

Run the current shortcut again with `output` as input.

### run

```cherri
run(text shortcutName, variable input)
```

Run the named shortcut with `input` as its input.

### searchShortcuts

```cherri
searchShortcuts(text query)
```

## Apple Intelligence

```cherri
#include 'actions/intelligence'
```

Requires a device that supports Apple Intelligence. Output is non-deterministic — keep prompts simple and test output consistency.

### generateImage

```cherri
enum imagePlaygroundStyle {
    'animation', 'illustration', 'sketch',
    'chatgpt', 'chatgpt_oil_painting', 'chatgpt_watercolor',
    'chatgpt_vector', 'chatgpt_anime', 'chatgpt_print',
}

enum saveToPlaygroundBehavior {
    'always', 'askWhenRun', 'never',
}

generateImage(text prompt, variable ?image, imagePlaygroundStyle ?style = "animation", saveToPlaygroundBehavior ?saveToPlayground = "always")
```

Generate an image using the Image Playground app. Pass an optional `image` as a reference subject.

### askChatGPT

```cherri
enum generativeResultType {
    'Text', 'Number', 'Date', 'Boolean', 'List', 'Dictionary',
}

askChatGPT(text prompt, bool ?followUp = false, generativeResultType ?resultType = "Automatic")
```

### askLLM

```cherri
enum LLMModel {
    'Private Cloud Compute',
    'Apple Intelligence on Device',
    'ChatGPT',
}

enum generativeResultType {
    'Text', 'Number', 'Date', 'Boolean', 'List', 'Dictionary',
}

askLLM(text prompt, LLMModel ?model = "Private Cloud Compute", bool ?followUp = false, generativeResultType ?resultType = "Automatic")
```

`followUp = true` enables interactive follow-up prompts.

### askDeviceLLM

```cherri
enum generativeResultType {
    'Text', 'Number', 'Date', 'Boolean', 'List', 'Dictionary',
}

askDeviceLLM(text prompt, bool ?followUp = false, generativeResultType ?resultType = "Automatic")
```

### askCloudLLM

```cherri
enum generativeResultType {
    'Text', 'Number', 'Date', 'Boolean', 'List', 'Dictionary',
}

askCloudLLM(text prompt, bool ?followUp = false, generativeResultType ?resultType = "Automatic")
```

Uses Private Cloud Compute.

### adjustTextTone

```cherri
enum textTone {
    'friendly', 'professional', 'concise',
}

adjustTextTone(text text, textTone tone): text
```

### generateList

```cherri
generateList(text text): text
```

Generate a list from text (Writing Tools).

### generateTable

```cherri
generateTable(text text): text
```

### generateProofread

```cherri
generateProofread(text text): text
```

### generateRewrite

```cherri
generateRewrite(text text): text
```

### generateSummary

```cherri
generateSummary(text text): text
```

### generateKeyPoints

```cherri
generateKeyPoints(text text): text
```

## Music

```cherri
#include 'actions/music'
```

### addToMusic

```cherri
addToMusic(variable songs)
```

Add music to the library.

### getCurrentSong

```cherri
getCurrentSong()
```

### getMusicDetail

```cherri
enum musicDetail {
    'Title', 'Album', 'Artist', 'Album Artist', 'Genre', 'Composer',
    'Date Added', 'Media Kind', 'Duration', 'Play Count', 'Track Number',
    'Disc Number', 'Album Artwork', 'Is Explicit', 'Lyrics',
    'Release Date', 'Comments', 'Is Cloud Item', 'Skip Count',
    'Last Played Date', 'Rating', 'File Path', 'Name',
}

getMusicDetail(variable music, musicDetail detail)
```

### playMusic

```cherri
enum shuffleMode {
    'Off', 'Songs',
}

enum repeatMode {
    'None', 'One', 'All',
}

playMusic(variable music, shuffleMode ?shuffle, repeatMode ?repeat)
```

### selectMusic

```cherri
selectMusic(bool ?selectMultiple = false)
```

### clearUpNext

```cherri
clearUpNext()
```

Clear the playback queue.

### pause

```cherri
pause()
```

### play

```cherri
play()
```

### playNext

```cherri
playNext(variable music)
```

Add music to play next in the queue.

### playLater

```cherri
playLater(variable music)
```

Add music to the end of the queue.

### seek

```cherri
enum timerDuration {
    'hr', 'min', 'sec',
}

enum seekBehavior {
    'To Time', 'Forward By', 'Backward By',
}

seek(number magnitude, timerDuration duration, seekBehavior ?behavior = "To Time")
```

### skipBack

```cherri
skipBack()
```

### skipFwd

```cherri
skipFwd()
```

### togglePlayPause

```cherri
togglePlayPause()
```

### addToPlaylist

```cherri
addToPlaylist(text playlistName, variable songs)
```

### getPlaylistSongs

```cherri
getPlaylistSongs(variable playlistName): array
```

## Translation

```cherri
#include 'actions/translation'
```

Supported language codes: `ar_AE`, `zh_CN`, `zh_TW`, `nl_NL`, `en_GB`, `en_US`, `fr_FR`, `de_DE`, `id_ID`, `it_IT`, `jp_JP`, `ko_KR`, `pl_PL`, `pt_BR`, `ru_RU`, `es_ES`, `th_TH`, `tr_TR`, `vn_VN`.

### detectLanguage

```cherri
detectLanguage(text input): text
```

### translate

```cherri
enum language {
    'ar_AE', 'zh_CN', 'zh_TW', 'nl_NL', 'en_GB', 'en_US',
    'fr_FR', 'de_DE', 'id_ID', 'it_IT', 'jp_JP', 'ko_KR',
    'pl_PL', 'pt_BR', 'ru_RU', 'es_ES', 'th_TH', 'tr_TR', 'vn_VN',
}

translate(text text, language to, language ?from = "Detected language"): text
```

## Accessibility

```cherri
#include 'actions/a11y'
```

### setAutoAnswerCalls

```cherri
setAutoAnswerCalls(bool status)
```

### setBackgroundSound

```cherri
enum backgroundSound {
    'BalancedNoise', 'BrightNoise', 'DarkNoise',
    'Ocean', 'Rain', 'Stream',
}

setBackgroundSound(backgroundSound ?sound = "BalancedNoise")
```

### setBackgroundSoundsVolume

```cherri
setBackgroundSoundsVolume(float volume)
```

### setBackgroundSounds

```cherri
setBackgroundSounds(bool status)
```

### setMediaBackgroundSounds

```cherri
setMediaBackgroundSounds(bool status)
```

### setSwitchControl

```cherri
setSwitchControl(bool status)
```

### toggleAutoAnswerCalls

```cherri
toggleAutoAnswerCalls()
```

### toggleBackgroundSounds

```cherri
toggleBackgroundSounds()
```

### toggleMediaBackgroundSounds

```cherri
toggleMediaBackgroundSounds()
```

### toggleSwitchControl

```cherri
toggleSwitchControl()
```

### setClosedCaptionsSDH

```cherri
setClosedCaptionsSDH(bool status)
```

### setLEDFlash

```cherri
setLEDFlash(bool status)
```

### setLeftRightBalance

```cherri
setLeftRightBalance(bool status, number ?value)
```

### setLiveCaptions

```cherri
setLiveCaptions(bool status)
```

### setMonoAudio

```cherri
setMonoAudio(bool status)
```

### setSoundRecognition

```cherri
enum soundRecognitionOperations {
    'pause', 'activate', 'toggle',
}

setSoundRecognition(soundRecognitionOperations ?operation = "activate")
```

### toggleClosedCaptionsSDH

```cherri
toggleClosedCaptionsSDH()
```

### toggleLEDFlash

```cherri
toggleLEDFlash()
```

### toggleLeftRightBalance

```cherri
toggleLeftRightBalance(number ?value)
```

### toggleLiveCaptions

```cherri
toggleLiveCaptions()
```

### toggleMonoAudio

```cherri
toggleMonoAudio()
```

### magnifierDescribe

```cherri
magnifierDescribe()
```

Describe what is in front of the camera (Magnifier).

### magnifierReader

```cherri
magnifierReader()
```

Open Magnifier's reader.

### magnifierPointAndSpeak

```cherri
magnifierPointAndSpeak()
```

### setClassicInvert

```cherri
setClassicInvert(bool status)
```

### setColorFilters

```cherri
setColorFilters(bool status)
```

### setReduceMotion

```cherri
setReduceMotion(bool status)
```

### setReduceTransparency

```cherri
setReduceTransparency(bool status)
```

### setSmartInvert

```cherri
setSmartInvert(bool status)
```

### setTextSize

```cherri
enum textSizes {
    'Accessibility Extra Extra Extra Large',
    'Accessibility Extra Extra Large',
    'Accessibility Extra Large',
    'Accessibility Large',
    'Accessibility Medium',
    'Extra Extra Extra Large',
    'Extra Extra Large',
    'Extra Large',
    'Default',
    'Medium',
    'Small',
    'Extra Small',
}

setTextSize(textSizes size)
```

### setVoiceControl

```cherri
setVoiceControl(bool status)
```

### setWhitePoint

```cherri
setWhitePoint(bool status)
```

### setZoom

```cherri
setZoom(bool status)
```

### toggleClassicInvert

```cherri
toggleClassicInvert()
```

### toggleColorFilters

```cherri
toggleColorFilters()
```

### toggleReduceMotion

```cherri
toggleReduceMotion()
```

### toggleReduceTransparency

```cherri
toggleReduceTransparency()
```

### toggleSmartInvert

```cherri
toggleSmartInvert()
```

### toggleVoiceControl

```cherri
toggleVoiceControl()
```

### toggleWhitePoint

```cherri
toggleWhitePoint()
```

### toggleZoom

```cherri
toggleZoom()
```

## Cryptography

```cherri
#include 'actions/crypto'
```

### base64Decode

```cherri
base64Decode(variable input): text
```

### base64Encode

```cherri
base64Encode(variable encodeInput): text
```

### hash

```cherri
enum hashType {
    'MD5', 'SHA1', 'SHA256', 'SHA512',
}

hash(variable input, hashType ?type = "MD5"): text
```

## macOS Only

```cherri
#include 'actions/mac'
```

All actions in this section are macOS-only and will not run on iOS/iPadOS.

### getApps

```cherri
getApps(): array
```

Get the list of installed applications.

### makeDiskImage

```cherri
makeDiskImage(text name, variable contents, bool ?encrypt = false)
```

Create a new disk image from `contents` (files/folders).

### makeSizedDiskImage

```cherri
makeSizedDiskImage(text name, variable contents, text ?size = "1 GB", bool ?encrypt = false)
```

### takeInteractiveScreenshot

```cherri
enum screenshotSelection {
    'Window', 'Custom',
}

takeInteractiveScreenshot(screenshotSelection ?selection = "Window")
```

### displaySleep

```cherri
displaySleep()
```

Put the Mac display to sleep (device stays awake).

### sleep

```cherri
sleep()
```

Put the Mac to sleep.

### startScreensaver

```cherri
startScreensaver()
```

### runAppleScript

```cherri
runAppleScript(variable input, text script)
```

Run an AppleScript. `input` is accessible inside the script.

### runJSAutomation

```cherri
runJSAutomation(variable input, text script)
```

Run a JavaScript for Automation (JXA) script.

### runShellScript

```cherri
runShellScript(text script, variable input, text ?shell = "/bin/zsh", text ?inputMode = "to stdin")
```

Run a shell script. `inputMode` controls how `input` is passed (`"to stdin"` or as arguments).

### getWindows

```cherri
enum windowSorting {
    'Title', 'App Name', 'Width', 'Height',
    'X Position', 'Y Position', 'Window Index',
    'Name', 'Random',
}

enum sortOrder {
    'asc', 'desc',
}

getWindows(windowSorting ?sortBy, sortOrder ?orderBy, number ?limit)
```

### moveWindow

```cherri
enum windowPosition {
    'Top Left', 'Top Center', 'Top Right',
    'Middle Left', 'Center', 'Middle Right',
    'Bottom Left', 'Bottom Center', 'Bottom Right',
    'Coordinates',
}

moveWindow(variable window, windowPosition position, bool ?bringToFront = true)
```

### resizeWindow

```cherri
enum windowSize {
    'Fit Screen',
    'Top Half', 'Bottom Half', 'Left Half', 'Right Half',
    'Top Left Quarter', 'Top Right Quarter',
    'Bottom Left Quarter', 'Bottom Right Quarter',
    'Dimensions',
}

resizeWindow(variable window, windowSize configuration)
```
