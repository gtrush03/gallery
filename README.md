# Gallery

A local-first image gallery with folders, coverflow browsing, and a chromeless Mac app shell.

## Features

- Folder-based library, stored locally in the browser
- Coverflow browser with keyboard, drag, and swipe navigation
- Paste (`⌘V`), drag-and-drop, or upload to add images
- Per-image rename, crop, copy, expand
- Download all as PNG — batch export the current folder as a zip
- Chromeless macOS app shell (no Chrome toolbar)
- Dark UI with gold accents, custom app icon

## Screenshot

![Gallery screenshot](docs/screenshot.png)

## Install on Mac

```bash
git clone https://github.com/gtrush03/gallery.git ~/Downloads/gallery
cd ~/Downloads/gallery
./build-app.sh
open -a Gallery
```

`build-app.sh` creates `/Applications/Gallery.app`. After that, launch it from Spotlight or with `open -a Gallery`.

## Prerequisites

Google Chrome. The app shell launches Chrome with the `--app` flag to get a chromeless window. If Chrome is not installed, the build script will tell you.

## Run without installing

No build, no install — just open the HTML file:

```bash
open index.html
```

Any modern browser works; the Mac app shell only matters if you want the chromeless window.

## Tech stack

Plain HTML, CSS, and JS in a single `index.html` file. No build step, no package manager, no framework. The batch download feature loads [JSZip](https://stuk.github.io/jszip/) and [FileSaver.js](https://github.com/eligrey/FileSaver.js/) from a CDN at runtime.

Images are persisted in the browser (IndexedDB / localStorage), so the gallery is tied to the profile Chrome uses for the app.

## License

MIT — see [LICENSE](LICENSE).
