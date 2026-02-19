<div align="center">

# 📡 MenuBarOverflow

**See every menu bar icon — even the ones hidden behind the notch**

[![Swift](https://img.shields.io/badge/Swift-5.9-F05138?style=for-the-badge&logo=swift&logoColor=white)](https://swift.org)
[![macOS](https://img.shields.io/badge/macOS-13+-000000?style=for-the-badge&logo=apple&logoColor=white)](https://www.apple.com/macos)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-007AFF?style=for-the-badge&logo=swift&logoColor=white)](https://developer.apple.com/swiftui)

[Features](#-features) · [Getting Started](#-getting-started) · [Tech Stack](#️-tech-stack)

</div>

---

## ✨ Features

- **Multi-Row Grid Panel** — Displays all menu bar items in a scrollable popover grid, so nothing is hidden
- **Notch Detection** — Automatically identifies items obscured by the MacBook notch/Dynamic Island and highlights them with an orange border
- **Click Forwarding** — Click any item in the grid to open its real menu, using Accessibility API (AXPress) with CGEvent fallback
- **Live Screenshots** — Captures each menu bar item's actual icon via CGWindowList for accurate visual representation
- **Hidden Only Filter** — Toggle to show only the items hidden behind the notch
- **Permission Onboarding** — Guides users through granting Accessibility and Screen Recording permissions on first launch
- **Menu Bar App** — Runs quietly in the menu bar with no dock icon clutter

## 🚀 Getting Started

### Prerequisites

- macOS 13.0 (Ventura) or later
- Accessibility permissions (for click forwarding)
- Screen Recording permissions (for capturing menu bar item icons)

### Installation

```bash
# Clone the repository
git clone https://github.com/markksantos/MenuBarOverflow.git
cd MenuBarOverflow

# Open in Xcode
open MenuBarOverflow.xcodeproj
```

### Building

1. Open `MenuBarOverflow.xcodeproj` in Xcode
2. Select the MenuBarOverflow scheme
3. Build and run (Cmd+R)
4. Grant Accessibility and Screen Recording permissions when prompted

## 🛠️ Tech Stack

| Category | Technology |
|----------|-----------|
| Language | Swift 5.9 |
| UI Framework | SwiftUI |
| Platform APIs | CoreGraphics, Accessibility API, CGWindowList |
| Build System | Xcode |
| Min Target | macOS 13.0 (Ventura) |

## 📁 Project Structure

```
MenuBarOverflow/
├── App/
│   ├── MenuBarOverflowApp.swift      # App entry point (LSUIElement)
│   ├── AppDelegate.swift             # NSStatusItem + NSPopover setup
│   └── EventMonitor.swift            # Global click monitor for dismissal
├── Models/
│   ├── MenuBarItem.swift             # Data model for discovered items
│   └── AppState.swift                # Central state management
├── Services/
│   ├── MenuBarScanner.swift          # CGWindowList scan + AX matching
│   ├── ClickForwarder.swift          # AXPress + CGEvent click forwarding
│   ├── PermissionService.swift       # Accessibility + Screen Recording checks
│   └── NotchDetector.swift           # Screen geometry / notch detection
├── Views/
│   ├── OverflowPanelView.swift       # Main popover content with grid
│   ├── MenuBarItemView.swift         # Single item cell (icon + label)
│   └── PermissionPromptView.swift    # Onboarding for permissions
└── Resources/
    └── Assets.xcassets/
```

## 📄 License

MIT License © 2025 Mark Santos
