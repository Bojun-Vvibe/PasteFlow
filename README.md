# PasteFlow

A lightweight, native macOS clipboard manager that lives in your menu bar. Never lose a copied item again.

![macOS](https://img.shields.io/badge/macOS-13.0+-blue) ![Swift](https://img.shields.io/badge/Swift-5.0-orange) ![License](https://img.shields.io/badge/License-MIT-green)

## Features

- **Menu Bar App** — Runs quietly in the menu bar, zero Dock clutter
- **Clipboard History** — Automatically saves up to 200 clipboard entries
- **Smart Categories** — Auto-detects content type: Text, URL, Code, Email, Number, Path
- **Quick Search** — Filter history instantly with real-time search
- **Pin Important Items** — Pin entries so they survive history clears
- **One-Click Copy** — Click any item to copy it back to clipboard
- **Global Hotkey** — `Cmd + Shift + V` to open from anywhere
- **Persistent Storage** — History survives app restarts
- **Native UI** — Built with SwiftUI, follows macOS design language
- **Light & Dark Mode** — Adapts automatically to system appearance

## Screenshots

| Menu Bar Icon | Clipboard Panel |
|:---:|:---:|
| Lives in your menu bar | Clean, categorized clipboard history |

## Installation

### Option 1: Build from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/Bojun-Vvibe/PasteFlow.git
   cd PasteFlow
   ```

2. Open in Xcode:
   ```bash
   open ClipBoard.xcodeproj
   ```

3. Build and Run (`Cmd + R`)

### Option 2: Download Release

Download the latest `.app` from [Releases](https://github.com/Bojun-Vvibe/PasteFlow/releases) and drag it to `/Applications`.

## Usage

1. **Launch** — PasteFlow appears as an icon in your menu bar
2. **Copy anything** — It automatically captures clipboard content
3. **Click the menu bar icon** or press `Cmd + Shift + V` to open
4. **Click any item** to copy it back to your clipboard
5. **Filter by category** using the tabs (All, Text, URL, Code, Email, Number, Path)
6. **Search** to find specific items from history
7. **Pin** important items by hovering and clicking the pin button
8. **Clear history** via the trash icon (with option to preserve pinned items)

## Tech Stack

- **Language:** Swift 5
- **UI Framework:** SwiftUI
- **Platform:** macOS 13.0+ (Ventura and later)
- **Architecture:** NSStatusItem + NSPopover for menu bar integration
- **Storage:** UserDefaults with JSON encoding
- **Monitoring:** Timer-based NSPasteboard polling

## Project Structure

```
ClipBoard/
├── ClipBoard.xcodeproj
├── GenerateIcon.swift          # Programmatic app icon generator
├── ClipBoard/
│   ├── ClipBoardApp.swift      # App entry point & menu bar setup
│   ├── ClipboardManager.swift  # Core clipboard monitoring & storage
│   ├── ClipboardContentView.swift  # SwiftUI UI
│   ├── Info.plist
│   ├── ClipBoard.entitlements
│   └── Assets.xcassets/        # App icons & accent color
└── README.md
```

## Regenerate App Icons

The app icons are programmatically generated. To regenerate:

```bash
swift GenerateIcon.swift ClipBoard/Assets.xcassets/AppIcon.appiconset
```

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15.0+ (for building from source)

## License

MIT License. See [LICENSE](LICENSE) for details.
