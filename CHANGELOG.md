# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Calendar Versioning](https://calver.org/) (`vYY.MM.DD.N`).

## [Unreleased]

## [v26.12.30.1] - 2026-12-30

### Added
- The app updates itself. It looks for a new version once a day, and Check for Updates… in the app menu and in Settings asks at once. When one is found while you work in another app, the menu bar panel shows it instead of opening a window. This version still has to be installed by hand.
- Test versions: turn on "Offer test versions too" in Settings or in the Help menu to get new things early. It is off by default.
- A Settings window (⌘,).
- A menu bar with every command: Apply Format (⌘↩), Restore Automatically, Refresh Devices (⌘R) and Open Main Window (⌘0).

### Changed
- The app has a new, calmer look that follows your accent colour, light and dark mode, Increase contrast and Reduce motion.
- While a window is open, the app is in the Dock and in ⌘-Tab, so the window is easy to find again.
- When there are no formats to choose from, the window says why.

## [v26.12.02.2] - 2026-12-02

### Added
- Hold App Nap while automatic format restore is armed, so macOS cannot suspend a pending restore (#3).
- What's New sheet: after an upgrade the app shows the changelog sections newer than the last acknowledged version, and the menu bar's What's New… entry shows the full release history.

## [v26.09.28.6] - 2026-09-28

### Added
- Native macOS application icon (`Resources/AppIcon.icns` and `Resources/AppIcon.png`) featuring dark squircle aesthetic with soundwave & protective shield motif.
- Configured `CFBundleIconFile` and `CFBundleIconName` in app bundle `Info.plist`.
- Added `scripts/generate-icon.sh` to generate Apple `.icns` files using macOS built-in `sips` and `iconutil`.

### Changed
- Bumped app bundle versioning to `26.09.28.6`.

## [v26.09.28.5] - 2026-09-28

### Added
- Integrated `unquarantine.command` script directly inside `AudioFormatGuard.zip` archive and standalone release assets to allow one-click Gatekeeper quarantine removal.
- Documentation for Gatekeeper quarantine handling and `unquarantine.command` usage in `README.md`.

### Changed
- Bumped app bundle versioning to `26.09.28.5`.

## [v26.09.28.4] - 2026-09-28

### Added
- Automatic building of universal macOS binary (`AudioFormatGuard`), app bundle (`Audio Format Guard.app`), and zip archives in GitHub Actions CI/CD workflow.
- GitHub Actions artifact uploading (`actions/upload-artifact@v4`) and automated GitHub Release publishing on version tags.
- Support for `--universal` and `--zip` flags in `build-app.sh`, producing both the application bundle and standalone binary.
- Added `unquarantine.command` script bundled in releases and archives to easily remove macOS Gatekeeper quarantine attributes and launch the app.
- Unit tests in `Tests/AudioFormatGuardTests` verifying format choice logic and configuration persistence.
- SwiftLint configuration (`.swiftlint.yml`) with zero lint violations across the codebase.

### Changed
- Bumped app bundle versioning to `26.09.28.4`.
- Updated `.gitignore` with backup and temporary file patterns (`*.bak`, `*.backup`).

## [v26.09.28.3] - 2026-09-28

### Changed
- Refined project description and README opening to emphasize real-world problem solving (preventing stereo fallback when AV receivers power off).
- Bumped app bundle versioning to `26.09.28.3`.

## [v26.09.28.2] - 2026-09-28

### Added
- Auto-scrolling in `SelectionColumn` using `ScrollViewReader` so the active selection (e.g. 192 kHz) is centered and visible on appear and change.
- High-resolution screenshots in `docs/` (`screenshot.png` and `menubar-popup.png`) embedded in `README.md`.
- `CHANGELOG.md` adhering to Keep a Changelog and CalVer specifications.
- Expanded `.gitignore` covering macOS system files, Xcode artifacts, SwiftPM metadata, and secret/env files.
- `FORCE_JAVASCRIPT_ACTIONS_TO_NODE24: true` in GitHub Actions CI workflow to ensure Node 24 runtime compatibility.
- App bundle build step in CI workflow.

### Changed
- Improved `install-app.sh` legacy watcher cleanup logic to be silent unless a legacy plist exists.
- Updated app bundle versioning to align with CalVer.

## [v26.09.28.1] - 2026-09-28

### Added
- Initial standalone native macOS menu bar app for Audio Format Guard.
- Hardware-agnostic CoreAudio output device format detection and persistence.
- Three-column linked format editor for sample rate, bit depth, and channel count.
- Automatic restore support on device reconnection and capability change events.
- Shell scripts for building, installing, and uninstalling login service (`build-app.sh`, `install-app.sh`, `uninstall-app.sh`).
- Project architecture documentation in `ARCHITECTURE.md`.
