# Cherri Stdlib: Data & IO Actions

Reference for data and IO-related actions in the Cherri standard library. Each section begins with the `#include` line required to make the category's actions available.

## Documents

```cherri
#include 'actions/documents'
```

### convertToUSDZ

```cherri
convertToUSDZ(variable file)
```
Converts a file to USDZ format.

### extractArchive

```cherri
extractArchive(variable file)
```
Extracts files from an archive. Returns the extracted files.

### makeArchive

```cherri
enum archiveFormat {
    '.zip', '.tar.gz', '.tar.bz2', '.tar.xz',
    '.tar', '.gz', '.cpio', '.iso',
}

makeArchive(variable files, archiveFormat ?format = ".zip", text ?name)
```
Creates an archive of `files` with optional `format` and `name`. Returns the archive file.

### addToBooks

```cherri
addToBooks(variable input)
```
Adds `input` to the Books app. `input` should be a PDF or epub file. Side effect: writes to Books library.

### markup

```cherri
markup(variable document)
```
Opens `document` in a markup editor (interactive). Returns edited document.

### appendToFile

```cherri
appendToFile(text filePath, text text)
```
Appends `text` to the file at `filePath`. Side effect: writes file.

### createFolder

```cherri
createFolder(text path)
```
Creates a folder at `path`. Side effect: filesystem.

### deleteFiles

```cherri
deleteFiles(variable input, bool ?immediately = false)
```
Deletes one or more files. When `immediately` is true, bypasses trash.

### fileSize

```cherri
enum fileSizeFormat {
    'Closest Unit', 'Bytes', 'Kilobytes', 'Megabytes',
    'Gigabytes', 'Terabytes', 'Petabytes',
    'Exabytes', 'Zettabytes', 'Yottabytes',
}

fileSize(variable file, fileSizeFormat format)
```
Returns the size of `file` in the specified unit.

### filterFiles

```cherri
enum filesSortBy {
    'File Size', 'File Extension', 'Creation Date',
    'File Path', 'Last Modified Date', 'Name', 'Random',
}

enum fileOrderings {
    'Smallest First', 'Biggest First', 'Latest First',
    'Oldest First', 'A to Z', 'Z to A',
}

filterFiles(variable files, number ?limit, filesSortBy ?sortBy, fileOrderings ?orderBy)
```
Filters and sorts a list of files. Returns filtered files.

### getFile

```cherri
getFile(text path, bool ?errorIfNotFound = true)
```
Gets a file from `path` within the Shortcuts folder. Returns file.

### getFileDetail

```cherri
enum fileDetail {
    'File Size', 'File Extension', 'Creation Date',
    'File Path', 'Last Modified Date', 'Name',
}

getFileDetail(variable file, fileDetail detail)
```
Returns a specific detail about `file`.

### getFileFromFolder

```cherri
getFileFromFolder(text folder, text path, bool ?errorIfNotFound = true)
```
Gets a file from a specified folder by relative path.

### getFileLink

```cherri
getFileLink(variable file)
```
Returns a sharable link for the provided file.

### getFolderContents

```cherri
getFolderContents(variable folder, bool ?recursive = false)
```
Returns contents of `folder`. Note: the docs header has a typo ("Get Folder Contacts"); the correct function name is `getFolderContents`.

### getParentDirectory

```cherri
getParentDirectory(variable input)
```
Returns the parent directory of the input path.

### getSelectedFiles

```cherri
getSelectedFiles()
```
Returns the currently selected files (Finder selection).

### labelFile

```cherri
enum fileLabel {
    'red', 'orange', 'yellow', 'green',
    'blue', 'purple', 'gray',
}

labelFile(variable file, fileLabel color)
```
Applies a Finder color label to `file`. Side effect: writes metadata.

### openFile

```cherri
openFile(variable file, bool ?askWhenRun = false)
```
Opens a file in its default application.

### prependToFile

```cherri
prependToFile(text filePath, text text)
```
Prepends `text` to the file at `filePath`. Side effect: writes file.

### rename

```cherri
rename(variable file, text newName)
```
Renames `file` to `newName`. Side effect: filesystem.

### reveal

```cherri
reveal(variable files)
```
Reveals files in Finder.

### saveFile

```cherri
saveFile(text path, variable content, bool ?overwrite = false)
```
Saves `content` to a file at `path`. Side effect: writes file.

Example:
```cherri
saveFile("/tmp/out.txt", "hello", true)
```

### saveFilePrompt

```cherri
saveFilePrompt(variable file, bool ?overwrite = false)
```
Interactive: prompts user to choose a save location for `file`.

### selectFile

```cherri
selectFile(bool ?selectMultiple = false)
```
Interactive: prompts user to pick one or more files. Returns the selection.

### selectFolder

```cherri
selectFolder(bool ?selectMultiple = false)
```
Interactive: prompts user to pick one or more folders. Returns the selection.

### appendNote

```cherri
appendNote(text note, text input)
```
Appends `input` to the specified note. Side effect: writes to Notes.

### openNote

```cherri
openNote(variable note)
```
Opens a note in the Notes app.

### showQuickNote

```cherri
showQuickNote()
```
Shows the Quick Note panel.

### print

```cherri
print(variable input)
```
Sends `input` to a printer. Side effect: printing.

### makeQRCode

```cherri
enum QRCodeErrorCorrection {
    'Low', 'Medium', 'Quartile', 'High',
}

makeQRCode(text input, QRCodeErrorCorrection ?errorCorrection = "Medium", color ?foregroundColor = [{float 0} {float 0} {float 0} {float 1}], color ?backgroundColor = [{float 2} {float 2} {float 2} {float 1}])
```
Generates a QR code image encoding `input`. Returns image.

## PDF

```cherri
#include 'actions/pdf'
```

### getPDFText

```cherri
getPDFText(variable pdfFile, bool ?richText = false, bool ?combinePages = true, text ?headerText, text ?footerText)
```
Extracts text from a PDF. Returns text (or rich text). `combinePages` merges pages into one string.

### makeImageFromPDFPage

```cherri
enum colorSpace {
    'RGB', 'Gray',
}

makeImageFromPDFPage(variable pdf, colorSpace ?colorSpace = "RGB", text ?pageResolution = "300")
```
Rasterizes PDF page(s) to an image at the given DPI. Returns image.

### makePDF

```cherri
enum PDFMergeBehaviors {
    'Append', 'Shuffle',
}

makePDF(variable input, bool ?includeMargin = false, PDFMergeBehaviors ?mergeBehavior = "Append")
```
Creates a PDF from `input` (images, rich text, etc.). Returns PDF file.

### optimizePDF

```cherri
optimizePDF(variable pdfFile)
```
Returns a compressed version of `pdfFile`.

### splitPDF

```cherri
splitPDF(variable pdf): array
```
Splits a PDF into individual page files. Returns an array of PDFs.

## Images

```cherri
#include 'actions/images'
```

### addToGIF

```cherri
addToGIF(variable image, variable gif, text ?delay = "0.25", bool ?autoSize = true, text ?width, text ?height)
```
Appends a frame to an existing GIF. Returns the updated GIF.

### getImageFrames

```cherri
getImageFrames(variable image)
```
Returns frames from an animated GIF as an array of images.

### makeGIF

```cherri
makeGIF(variable input, text ?delay = "0.3", number ?loops, text ?width, text ?height)
```
Creates a GIF from an array of images or a video. Returns GIF file.

### makeVideoFromGIF

```cherri
makeVideoFromGIF(variable gif, number ?loops = 1)
```
Converts a GIF to a video file. Returns video.

### combineImages

```cherri
enum imageCombineMode {
    'Vertically', 'In a Grid',
}

combineImages(variable images, imageCombineMode ?mode = "Vertically", number ?spacing = 1)
```
Combines multiple images into one. Returns combined image.

### convertImage

```cherri
enum convertImageFormats {
    'TIFF', 'GIF', 'PNG', 'BMP', 'PDF', 'HEIF',
}

convertImage(variable image, convertImageFormats format, float ?quality, bool ?preserveMetadata = true)
```
Converts `image` to a different format. Returns new image. Use `quality` for lossy formats.

### convertToJPEG

```cherri
convertToJPEG(variable image, number ?compressionQuality, bool ?preserveMetadata = true)
```
Converts `image` to JPEG. Returns JPEG file.

### cropImage

```cherri
enum cropImagePosition {
    'Center', 'Top Left', 'Top Right',
    'Bottom Left', 'Bottom Right', 'Custom',
}

cropImage(variable image, text ?width = "100", text ?height = "100", cropImagePosition ?position = "Center", text ?customPositionX, text ?customPositionY)
```
Crops `image` to the given size and anchor position. `customPositionX`/`Y` required when `position = "Custom"`.

### customImageMask

```cherri
customImageMask(variable image, variable customMaskImage)
```
Applies `customMaskImage` as a mask to `image`. Returns masked image.

### customImageOverlay

```cherri
enum customImageOverlayPosition {
    'Center', 'Top Left', 'Top Right',
    'Bottom Left', 'Bottom Right', 'Custom',
}

customImageOverlay(variable image, variable overlayImage, text ?width, text ?height, text ?rotation = "0", text ?opacity = "100", customImageOverlayPosition ?position = "Center", text ?customPositionX, text ?customPositionY)
```
Overlays `overlayImage` on `image` with fine-grained control.

### extractImageText

```cherri
extractImageText(variable image): text
```
OCR: extracts text from `image`. Returns text.

### flipImage

```cherri
enum flipImageDirection {
    'Horizontal', 'Vertical',
}

flipImage(variable image, flipImageDirection direction)
```
Flips `image` horizontally or vertically. Returns image.

### getImageDetail

```cherri
enum imageDetail {
    'Album', 'Width', 'Height', 'Date Taken',
    'Media Type', 'Photo Type', 'Is a Screenshot',
    'Is a Screen Recording', 'Location', 'Duration',
    'Frame Rate', 'Orientation', 'Camera Make',
    'Camera Model', 'Metadata Dictionary', 'Is Favorite',
    'File Size', 'File Extension', 'Creation Date',
    'File Path', 'Last Modified Date', 'Name',
}

getImageDetail(variable image, imageDetail detail)
```
Returns a specific detail about `image`.

### getImages

```cherri
getImages(variable input): array
```
Detects images inside `input` and returns them as an array.

### makeImageFromRichText

```cherri
makeImageFromRichText(variable pdf, text width, text height)
```
Renders rich text to an image at the specified dimensions. (Docs name the first parameter `pdf` but this action operates on rich text input.)

### maskImage

```cherri
enum maskImageType {
    'Rounded Rectangle', 'Ellipse', 'Icon',
}

maskImage(variable image, maskImageType type, text ?radius)
```
Applies a predefined mask shape to `image`. Returns masked image.

### overlayImage

```cherri
overlayImage(variable image, variable overlayImage)
```
Overlays `overlayImage` on top of `image`. Simpler variant of `customImageOverlay`.

### removeBackground

```cherri
removeBackground(variable image, bool ?crop = false)
```
Removes the background from `image`. When `crop` is true, crops to the subject. Returns image.

### resizeImage

```cherri
resizeImage(variable image, text width, text ?height)
```
Resizes `image` to the given dimensions. If `height` is omitted, aspect ratio is preserved.

### resizeImageByLongestEdge

```cherri
resizeImageByLongestEdge(variable image, text length)
```
Resizes so that the longest edge equals `length`.

### resizeImageByPercent

```cherri
resizeImageByPercent(variable image, text percentage)
```
Scales `image` by a percentage.

### rotateMedia

```cherri
rotateMedia(variable media, text degrees)
```
Rotates an image or video by `degrees`.

### stripImageMetadata

```cherri
stripImageMetadata(variable image)
```
Removes metadata (EXIF, etc.) from `image`. Returns image.

## Photos

```cherri
#include 'actions/photos'
```

### createAlbum

```cherri
createAlbum(text name, variable ?images)
```
Creates a new album in Photos, optionally with initial images. Side effect: writes to Photos.

### deletePhotos

```cherri
deletePhotos(variable photos)
```
Deletes photos from the Photos library. Side effect: destructive.

### getLastImport

```cherri
getLastImport()
```
Returns photos from the most recent import.

### getLatestBursts

```cherri
getLatestBursts(number count)
```
Returns the `count` most recent burst photos.

### getLatestLivePhotos

```cherri
getLatestLivePhotos(number count)
```
Returns the `count` most recent Live Photos.

### getLatestPhotos

```cherri
getLatestPhotos(number count, bool ?includeScreenshots = true)
```
Returns the `count` most recent photos.

### getLatestScreenshots

```cherri
getLatestScreenshots(number count)
```
Returns the `count` most recent screenshots.

### getLatestVideos

```cherri
getLatestVideos(number count)
```
Returns the `count` most recent videos.

### removeFromAlbum

```cherri
removeFromAlbum(variable photo, text album)
```
Removes `photo` from the named `album`. Side effect: modifies Photos library.

### renameAlbum

```cherri
renameAlbum(variable album, text newTitle)
```
Renames an album.

### savePhoto

```cherri
savePhoto(variable image, text ?album = "Recents")
```
Saves `image` to the Photos library, optionally into a named album. Side effect: writes to Photos.

### searchPhotos

```cherri
searchPhotos(text criteria): array
```
Searches the Photos library by `criteria`. Returns matching photos.

### selectPhotos

```cherri
selectPhotos(bool ?selectMultiple = false)
```
Interactive: prompts user to select from their photo library.

## Media

```cherri
#include 'actions/media'
```

### searchAppStore

```cherri
searchAppStore(text query)
```
Searches the App Store for `query`. Returns results.

### showIniTunes

```cherri
showIniTunes(variable product)
```
Reveals `product` in iTunes / App Store.

### takeScreenshot

```cherri
takeScreenshot(bool ?mainMonitorOnly = false)
```
Captures a screenshot. Returns image.

### encodeAudio

```cherri
enum audioFormats {
    'M4A', 'AIFF',
}

enum audioSpeeds {
    '0.5X', 'Normal', '2X',
}

encodeAudio(variable audio, audioFormats ?format = "M4A", audioSpeeds ?speed = "Normal")
```
Re-encodes `audio` in a different format and/or speed. Returns new audio file.

### playSound

```cherri
playSound(variable input)
```
Plays a sound. Side effect: audio output.

### recordAudio

```cherri
enum audioQuality {
    'Normal', 'Very High',
}

enum audioStart {
    'On Tap', 'Immediately',
}

recordAudio(audioQuality ?quality = "Normal", audioStart ?start = "On Tap")
```
Interactive: prompts user to record audio. Returns audio file.

### takeVideo

```cherri
enum cameraOrientation {
    'Front', 'Back',
}

enum videoQuality {
    'Low', 'Medium', 'High',
}

enum recordingStart {
    'On Tap', 'Immediately',
}

takeVideo(cameraOrientation ?camera = "Front", videoQuality ?quality = "High", recordingStart ?recordingStart = "Immediately")
```
Interactive: prompts user to record a video. Returns video.

### takePhoto

```cherri
takePhoto(number ?count = 1, bool ?showPreview = true)
```
Interactive: prompts user to take one or more photos. Returns images.

### setMetadata

```cherri
setMetadata(variable media, variable ?artwork, text ?title, text ?artist, text ?album, text ?genre, text ?year)
```
Sets metadata tags on audio/video. Returns updated media.

### stripMediaMetadata

```cherri
stripMediaMetadata(variable media)
```
Strips metadata from an audio or video file.

### getPodcastDetail

```cherri
enum podcastDetail {
    'Feed URL', 'Genre', 'Episode Count', 'Artist',
    'Store ID', 'Store URL', 'Artwork', 'Artwork URL', 'Name',
}

getPodcastDetail(variable podcast, podcastDetail detail)
```
Returns a specific detail from a podcast object.

### getPodcasts

```cherri
getPodcasts()
```
Returns the user's subscribed podcasts.

### playPodcast

```cherri
playPodcast(variable podcast)
```
Starts playing `podcast`. Side effect: audio playback.

### searchPodcasts

```cherri
searchPodcasts(text query)
```
Searches the Podcasts directory for `query`.

### getShazamDetail

```cherri
enum shazamDetail {
    'Apple Music ID', 'Artist', 'Title', 'Is Explicit',
    'Lyrics Snippet', 'Lyric Snippet Synced', 'Artwork',
    'Video URL', 'Shazam URL', 'Apple Music URL', 'Name',
}

getShazamDetail(variable input, shazamDetail detail)
```
Returns a specific detail from a Shazam result.

### startShazam

```cherri
startShazam(bool ?show = true, bool ?showError = true)
```
Interactive: prompts user to play audio for Shazam recognition. Returns Shazam result.

### encodeVideo

```cherri
enum encodeVideoSizes {
    '640×480', '960×540', '1280×720', '1920×1080',
    '3840×2160', 'HEVC 1920×1080', 'HEVC 3840x2160',
    'ProRes 422',
}

enum encodeVideoSpeeds {
    '0.5X', 'Normal', '2X',
}

encodeVideo(variable video, encodeVideoSizes ?size = "Passthrough", encodeVideoSpeeds ?speed = "Normal", bool ?preserveTransparency = false)
```
Re-encodes `video` to a different size/speed/format. Returns new video.

### trimVideo

```cherri
trimVideo(variable video)
```
Interactive: prompts user to trim `video`. Returns trimmed video.

### searchVoiceMemos

```cherri
searchVoiceMemos(text search): array
```
Searches voice memos for `search`. Returns matching memos.

## Web

```cherri
#include 'actions/web'
```

### openCustomXCallbackURL

```cherri
openCustomXCallbackURL(text url, text ?successKey, text ?cancelKey, text ?errorKey, text ?successURL)
```
Opens an x-callback-url with custom response key mappings.

### getArticle

```cherri
getArticle(text webpage)
```
Extracts the readable article from `webpage`.

### getArticleDetail

```cherri
getArticleDetail(variable article, text detail)
```
Returns a specific detail from an extracted article.

### getGifs

```cherri
getGifs(text query, number ?gifs = 1)
```
Returns `gifs` count GIFs from Giphy matching `query`.

### searchGiphy

```cherri
searchGiphy(text query)
```
Opens a Giphy search for `query`.

### downloadURL

```cherri
downloadURL(text url, dictionary ?headers)
```
Performs a GET request against `url` and returns the response body. Use `headers` for custom request headers.

Example:
```cherri
@data = downloadURL("https://api.example.com/data")
```

### fileRequest

```cherri
enum HTTPMethod {
    'POST', 'PUT', 'PATCH', 'DELETE',
}

fileRequest(text url, HTTPMethod ?method, dictionary ?body, dictionary ?headers)
```
Sends a file upload request (multipart) to `url`.

### formRequest

```cherri
enum HTTPMethod {
    'POST', 'PUT', 'PATCH', 'DELETE',
}

formRequest(text url, HTTPMethod ?method, dictionary ?body, dictionary ?headers)
```
Sends a form-encoded request to `url`.

### jsonRequest

```cherri
enum HTTPMethod {
    'POST', 'PUT', 'PATCH', 'DELETE',
}

jsonRequest(text url, HTTPMethod ?method, dictionary ?body, dictionary ?headers)
```
Sends a JSON request to `url`. Returns response body.

### getRSS

```cherri
getRSS(number items, text url)
```
Fetches up to `items` items from the RSS feed at `url`.

### getRSSFeeds

```cherri
getRSSFeeds(text urls)
```
Fetches RSS entries from multiple feed URLs.

### addToReadingList

```cherri
addToReadingList(text ...url)
```
Adds one or more URLs to Safari's Reading List. Variadic parameter.

### getCurrentURL

```cherri
getCurrentURL()
```
Returns the current URL in Safari.

### getWebpageContents

```cherri
getWebpageContents(text url)
```
Returns the HTML contents of `url` via Safari.

### getWebPageDetail

```cherri
enum webpageDetail {
    'Page Contents', 'Page Selection', 'Page URL', 'Name',
}

getWebPageDetail(variable webpage, webpageDetail detail)
```
Returns a specific detail about a webpage object.

### runJavaScriptOnWebpage

```cherri
runJavaScriptOnWebpage(text javascript)
```
Runs `javascript` in the current Safari page. Returns result.

### searchWeb

```cherri
enum searchEngine {
    'Amazon', 'Bing', 'DuckDuckGo', 'eBay',
    'Google', 'Reddit', 'Twitter', 'Yahoo!', 'YouTube',
}

searchWeb(searchEngine engine, text query)
```
Performs a web search in the specified engine.

### showWebpage

```cherri
showWebpage(text url, bool ?useReader)
```
Opens `url` in Safari, optionally in Reader mode.

### expandURL

```cherri
expandURL(text url)
```
Expands a shortened/redirect URL to its final destination.

### getURLDetail

```cherri
enum URLDetail {
    'Scheme', 'User', 'Password', 'Host',
    'Port', 'Path', 'Query', 'Fragment',
}

getURLDetail(text url, URLDetail detail)
```
Returns a specific component of `url`.

### getURLHeaders

```cherri
getURLHeaders(text url)
```
Performs a HEAD request and returns response headers.

### getURLs

```cherri
getURLs(text input): array
```
Extracts URLs from arbitrary `input` text. Returns an array.

### openURL

```cherri
openURL(text url)
```
Opens `url` in the default browser.

### openXCallbackURL

```cherri
openXCallbackURL(text url)
```
Opens a standard x-callback-url.

### url

```cherri
url(text ...url)
```
Constructs a URL value from one or more text parts. Variadic.

### urlDecode

```cherri
urlDecode(text input): text
```
Percent-decodes `input`.

### urlEncode

```cherri
urlEncode(text input): text
```
Percent-encodes `input` for use in URLs.

## Network

```cherri
#include 'actions/network'
```

### getExternalIP

```cherri
enum IPTypes {
    'IPv4', 'IPv6',
}

getExternalIP(IPTypes ?type = "IPv4"): text
```
Returns the device's external (public) IP address.

### getLocalIP

```cherri
enum IPTypes {
    'IPv4', 'IPv6',
}

getLocalIP(IPTypes ?type = "IPv4"): text
```
Returns the device's local IP address.

### isOnline

```cherri
isOnline()
```
Returns whether the device has internet connectivity. Alias for `getExternalIP`.

### connectToServer

```cherri
connectToServer(text url)
```
Connects to a file server (SMB, AFP, etc.) at `url`. Side effect: mounts share.

### runSSHScript

```cherri
enum SSHScriptAuthType {
    'Password', 'SSH Key',
}

runSSHScript(text script, variable input, text host, text port, text user, SSHScriptAuthType authType, text password)
```
Executes an SSH script against the specified host using password or SSH key auth. Returns script output.

### getCellularDetail

```cherri
enum cellularDetail {
    'Carrier Name', 'Radio Technology', 'Country Code',
    'Is Roaming Abroad', 'Number of Signal Bars',
}

getCellularDetail(cellularDetail detail)
```
Returns a specific detail about the current cellular network.

### getWifiDetail

```cherri
enum wifiDetail {
    'Network Name', 'BSSID', 'Wi-Fi Standard',
    'RX Rate', 'TX Rate', 'RSSI', 'Noise',
    'Channel Number', 'Hardware MAC Address',
}

getWifiDetail(wifiDetail detail)
```
Returns a specific detail about the current Wi-Fi network.
