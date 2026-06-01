# MenuBarOverflow — Overnight Worklog

## What it is

A native macOS menu bar utility that surfaces **every** menu bar status item —
including the ones hidden behind the MacBook notch — in a scrollable grid
popover, and forwards a click to the real item so you can open its menu. Built
with Swift + SwiftUI, using CGWindowList to enumerate status-item windows,
ScreenCapture to grab each item's icon, the Accessibility API (AXPress) with a
CGEvent synthetic-click fallback for click forwarding, and `NSScreen`
auxiliary-area geometry to detect the notch.

Stack: Swift 5 (built with the Xcode 26.5 / Swift 6.3 toolchain in Swift 5
language mode), SwiftUI, AppKit, CoreGraphics, ApplicationServices,
ServiceManagement. Hand-authored Xcode project (`objectVersion 56`). Menu bar
agent app (`LSUIElement`), min deployment target macOS 13.0.

## Starting state

The repo had a single commit and a complete, **compiling** first draft: the
status item, transient popover, scanner, notch detector, click forwarder,
permission service + onboarding view, and the SwiftUI grid panel were all
present and wired. It built clean out of the box (`** BUILD SUCCEEDED **`) with
no source warnings.

What was missing relative to a shippable 1.0:
- No app icon (the `AppIcon.appiconset` had size slots but **no image files**).
- No launch-at-login (a listed finish task).
- No tests, no test target, no shared scheme.
- No CI.
- No release/packaging script.
- A few real robustness issues in the scanner/notch code (see below).
- README described an Xcode-only flow and didn't mention launch-at-login,
  building from CLI, or how to sign/notarize for distribution.

**Honest starting completeness: ~60%** (matches triage). Core flow drafted and
builds; finishing/quality/distribution work outstanding.

## What I changed, fixed, added, built

### Launch at login (`MenuBarOverflow/Services/LaunchAtLogin.swift` — new)
- Wraps `SMAppService.mainApp` with safe register/unregister and error logging
  via `os.Logger`. `setEnabled` is idempotent and returns success/failure.
- `AppState` (`Models/AppState.swift`) now has a `launchAtLogin` published
  property seeded from the **live OS state** in `init()`; its `didSet` registers
  the login item and **reverts to the real OS state on failure** (no recursion).
- Added `allPermissionsGranted` helper to `AppState`.
- Wired a footer **options menu** (`Views/OverflowPanelView.swift`) with a
  "Launch at Login" toggle and "Quit" (⌘Q), replacing the bare Quit button.

### Permission & scan hardening (`App/AppDelegate.swift`)
- Re-check permissions **every time the panel opens** so a grant made in System
  Settings while the app is running is reflected immediately.
- Moved the menu bar scan **off the main thread** (`scanQueue`,
  `qos: .userInitiated`) so window enumeration + per-item screenshot capture +
  AX lookups don't hitch the popover; results marshalled back to main.
- Clear the item list when screen recording isn't granted; `makeKey()` the
  popover window on show.

### Scanner / notch correctness (`Services/MenuBarScanner.swift`, `Services/NotchDetector.swift`)
- Named the magic window layer (`statusItemWindowLayer = 25`, i.e.
  `kCGStatusWindowLevel`).
- Consolidated the status-item size/position guards (height ≤ menu bar, near the
  top, width 8…150) and skip `Window Server`/`WindowServer`-owned chrome.
- **Bug fix in `NotchDetector`:** the original added `frame.origin.x` to the
  auxiliary-area X values, but `auxiliaryTopLeftArea`/`auxiliaryTopRightArea` are
  already in global screen coordinates — double-counting the origin would
  misplace the notch rect on a non-primary display. Now uses the global coords
  directly and guards against a zero/negative-width notch.
- Extracted a **pure** `NotchDetector.notchInfo(auxLeftMaxX:auxRightMinX:menuBarHeight:)`
  so the geometry is unit-testable without an attached screen; `detect()` calls it.

### App icon (`scripts/appicon.svg`, `scripts/generate-appicon.sh` — new; `AppIcon.appiconset`)
- Designed a clean macOS-style mark: rounded-square surface, a menu bar strip
  with a notch cutout, and a 2×2 grid of icon slots with **one orange-highlighted
  slot** that mirrors the app's own "hidden by notch" orange border.
- `generate-appicon.sh` renders all 10 mac sizes (16→1024 px) via `rsvg-convert`
  and writes a `Contents.json` with filenames. `AppIcon.icns` now builds and is
  emplaced into the bundle (verified) — the previous "no app icon" gap is closed.

### Tests (`MenuBarOverflowTests/` — new) + project wiring
- Added a real **XCTest unit-test target** to the hand-written `project.pbxproj`
  (target, build files, file refs, Sources/Frameworks phases, target dependency
  + container proxy, Debug/Release configs with `TEST_HOST`/`BUNDLE_LOADER`,
  config list, registered in the project targets + `TargetAttributes`).
- Added a **shared scheme** (`xcshareddata/xcschemes/MenuBarOverflow.xcscheme`)
  with the test action so `xcodebuild test` and CI work non-interactively.
- `NotchDetectorTests`: notch rect geometry, no-notch when aux areas touch/overlap,
  item/notch intersection.
- `AppStateTests`: filtered-items (all vs hidden-only), `hiddenCount`,
  `allPermissionsGranted`.
- **8 tests, all passing** (`** TEST SUCCEEDED **`).

### CI (`.github/workflows/ci.yml` — new)
- Builds and runs the tests on `macos-15` via `xcodebuild test` on push/PR to
  `main`, with concurrency cancellation. YAML validated locally.

### Release packaging (`scripts/build-release.sh` — new)
- Clean Release build → copies `MenuBarOverflow.app` → `ditto` zip. Optional
  Developer ID signing via `DEVELOPER_ID` env var (hardened runtime + timestamp).
  Verified: produces a **universal (arm64 + x86_64)** `.app` with the icon
  embedded, plus `MenuBarOverflow.zip`.

### Docs (`README.md`)
- Documented launch-at-login, CLI build/test, the packaging + icon scripts, and
  a complete **sign → notarize → staple → publish** deploy section, plus a note
  that direct download (not MAS) is recommended given the Screen Recording +
  Accessibility requirements and the disabled sandbox. Updated the file tree.

## Current state

- **Builds?** Yes. Clean Debug **and** Release builds succeed with **zero source
  warnings** (only a benign "No AppIntents.framework" note).
- **Runs?** Yes. The Release binary launches as a menu bar agent without
  crashing. (Full interactive menu bar UX — scanning, click forwarding — needs a
  real logged-in GUI session with Accessibility + Screen Recording granted; it
  can't be exercised end-to-end in this headless run.)
- **Tests?** Yes — 8 unit tests, all green via `xcodebuild test`.
- **CI?** Present and YAML-valid (will run once pushed; not run here since I
  never push).

## How to run it locally

```bash
# Open in Xcode and run (Cmd+R)
open MenuBarOverflow.xcodeproj

# …or from the command line
xcodebuild build -project MenuBarOverflow.xcodeproj -scheme MenuBarOverflow \
  -configuration Release -destination 'platform=macOS'

# Tests
xcodebuild test -project MenuBarOverflow.xcodeproj -scheme MenuBarOverflow \
  -destination 'platform=macOS'

# Package a distributable build (build/MenuBarOverflow.app + .zip)
./scripts/build-release.sh
```

On first launch, grant **Accessibility** and **Screen Recording** in System
Settings → Privacy & Security when prompted. Click the menu bar grid icon to
open the panel.

## How to deploy (when ready)

Builds/runs locally without an Apple account, but Gatekeeper blocks unsigned
builds on other Macs. To distribute publicly:

1. `DEVELOPER_ID="Developer ID Application: <Name> (TEAMID)" ./scripts/build-release.sh`
2. `xcrun notarytool submit build/MenuBarOverflow.zip --keychain-profile "MBO_NOTARY" --wait`
3. `xcrun stapler staple build/MenuBarOverflow.app` then re-zip with `ditto`.
4. Attach the stapled zip (or a `.dmg`) to a GitHub Release.

Mac App Store is **not** recommended: the app needs Screen Recording +
Accessibility and currently disables the sandbox, which MAS requires.

## NEEDS FROM MARK

- **Apple Developer account** (paid) + a *Developer ID Application* certificate —
  required to sign and notarize for public download. Everything up to signing is
  automated in `scripts/build-release.sh`; I cannot create or use the cert.
- **Distribution decision:** direct download (recommended) vs. Mac App Store. I
  built for direct download; MAS would require enabling the sandbox and reworking
  the permission model.
- (Optional) Confirm the bundle identifier `com.menubaroverflow.app` and the
  marketing copyright year (`© 2025`) are what you want before release.

## Honest completeness now and what remains

**~88%.** Builds clean (Debug + Release), 8 passing tests, CI, a real app icon,
launch-at-login, a packaging script that produces a universal app + zip, and an
honest README. The architecture is sound and the geometry/scan bugs I could
reason about statically are fixed.

What remains (mostly requires a real Mac session and/or Mark's account):
- **Live device verification** on a notched MacBook with permissions granted:
  confirm the scanner picks up real status items, the notch highlight lands on
  the right items, and click forwarding (AXPress + CGEvent fallback) opens the
  correct menus. This needs an interactive GUI session, not a headless run.
- **Sign + notarize** for distribution (blocked on the Apple account above).
- Possible polish once dogfooded: AX-element matching tolerance, handling apps
  whose status items don't appear at window layer 25, and an empty-state hint
  when Accessibility is granted but no extras are exposed.
