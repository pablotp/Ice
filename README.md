<div align="center">
    <img src="Ice/Resources/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width=200 height=200>
    <h1>Ice</h1>
</div>

Ice is a powerful menu bar management tool. While its primary function is hiding and showing menu bar items, it aims to cover a wide variety of additional features to make it one of the most versatile menu bar tools available.

![Banner](https://github.com/user-attachments/assets/4423085c-4e4b-4f3d-ad0f-90a217c03470)

[![Download](https://img.shields.io/badge/download-latest-brightgreen?style=flat-square)](https://github.com/pablotp/Ice/releases/latest)
![Platform](https://img.shields.io/badge/platform-macOS-blue?style=flat-square)
![Requirements](https://img.shields.io/badge/requirements-macOS%2014%2B-fa4e49?style=flat-square)
[![Sponsor](https://img.shields.io/badge/Sponsor%20%E2%9D%A4%EF%B8%8F-8A2BE2?style=flat-square)](https://github.com/sponsors/jordanbaird)
[![Website](https://img.shields.io/badge/Website-015FBA?style=flat-square)](https://icemenubar.app)
[![License](https://img.shields.io/github/license/jordanbaird/Ice?style=flat-square)](LICENSE)

> [!IMPORTANT]
> **This is a maintained fork of [jordanbaird/Ice](https://github.com/jordanbaird/Ice)**, which has had no release since 0.11.12 and does not work on macOS 26 Tahoe or macOS 27 Golden Gate.
>
> It is modified from the original. Changes in this fork, starting December 2026:
>
> - Jordan Baird's unreleased `macos-26` branch, which fixes Ice on macOS 26.
> - macOS 27 support from [jordanbaird/Ice#980](https://github.com/jordanbaird/Ice/pull/980) by PWB97 and [jordanbaird/Ice#997](https://github.com/jordanbaird/Ice/pull/997) by Colin Wu and Piotr Durlej. See [MACOS27.md](MACOS27.md) for what works on macOS 27 and what does not.
> - Builds without an Apple Developer team. Releases are built by GitHub Actions and update from this repository.
>
> Ice is still licensed under the GPL-3.0, and every original copyright notice is kept. Please report problems with these builds [here](https://github.com/pablotp/Ice/issues), not upstream.

> [!NOTE]
> Ice is currently in active development. Some features have not yet been implemented. Download the latest release [here](https://github.com/pablotp/Ice/releases/latest) and see the roadmap below for upcoming features.

## Install

### Manual Installation

1. Download `Ice-<version>.dmg` (or `Ice-<version>.zip`) from the [latest release](https://github.com/pablotp/Ice/releases/latest) and move `Ice.app` into your `Applications` folder.
2. These builds are signed ad hoc, not with an Apple Developer ID, so macOS blocks them the first time. Either open **System Settings > Privacy & Security** and click **Open Anyway** after the first attempt to launch Ice, or run:

   ```sh
   xattr -dr com.apple.quarantine /Applications/Ice.app
   ```

3. Grant Accessibility access (required) and Screen Recording access (optional, for item images) when Ice asks. On macOS 27, Ice is not listed under **Privacy & Security > Accessibility**, which now holds only assistive apps. Look for it under **Device Control and Data Access** (macOS 27.0 to 27.2) or **System & App Protection Override** (macOS 27.3) instead.

macOS ties these permissions to the app's signature, which changes with every ad hoc build. If Ice keeps asking for a permission it already has after an update, remove Ice from that list in System Settings and grant it again:

```sh
tccutil reset Accessibility com.jordanbaird.Ice
tccutil reset ScreenCapture com.jordanbaird.Ice
```

### Homebrew

The `jordanbaird-ice` cask installs the original, unmaintained Ice, not this fork.

### Building from source

You need Xcode 26 or later. Building against the macOS 27 SDK needs Xcode 27, since Command Line Tools alone cannot build it. No Apple Developer team is needed:

```sh
xcodebuild -project Ice.xcodeproj -scheme Ice -configuration Release \
  -derivedDataPath build CODE_SIGN_IDENTITY=- build
```

The app is written to `build/Build/Products/Release/Ice.app`.

### Releases

Publishing a GitHub release runs the [Release workflow](.github/workflows/release.yml). Pushing a tag such as `v0.12.0` (or `v0.12.0-beta.1` for a pre-release) does the same: [Release from tag](.github/workflows/tag-release.yml) creates the release first. Either way, the workflow builds the tagged commit and attaches the DMG, the zip and checksums to the release. To let the built-in updater install new releases, create a key pair with Sparkle's `generate_keys`. Store the private key as the `SPARKLE_PRIVATE_KEY` secret and the public key as the `SPARKLE_PUBLIC_ED_KEY` repository variable. Each release then also gets a signed `appcast.xml`.

## Features/Roadmap

### Menu bar item management

- [x] Hide menu bar items
- [x] "Always-hidden" menu bar section
- [x] Show hidden menu bar items when hovering over the menu bar
- [x] Show hidden menu bar items when an empty area in the menu bar is clicked
- [x] Show hidden menu bar items by scrolling or swiping in the menu bar
- [x] Automatically rehide menu bar items
- [x] Hide application menus when they overlap with shown menu bar items
- [x] Drag and drop interface to arrange individual menu bar items
- [x] Display hidden menu bar items in a separate bar (e.g. for MacBooks with the notch)
- [x] Search menu bar items
- [x] Menu bar item spacing (BETA)
- [ ] Profiles for menu bar layout
- [ ] Individual spacer items
- [ ] Menu bar item groups
- [ ] Show menu bar items when trigger conditions are met

### Menu bar appearance

- [x] Menu bar tint (solid and gradient)
- [x] Menu bar shadow
- [x] Menu bar border
- [x] Custom menu bar shapes (rounded and/or split)
- [ ] Remove background behind menu bar
- [ ] Rounded screen corners
- [ ] Different settings for light/dark mode

### Hotkeys

- [x] Toggle individual menu bar sections
- [x] Show the search panel
- [x] Enable/disable the Ice Bar
- [x] Show/hide section divider icons
- [x] Toggle application menus
- [ ] Enable/disable auto rehide
- [ ] Temporarily show individual menu bar items

### Other

- [x] Launch at login
- [x] Automatic updates
- [ ] Menu bar widgets

## Why does Ice only support macOS 14 and later?

Ice uses a number of system APIs that are available starting in macOS 14. As such, there are no plans to support earlier versions of macOS.

## Gallery

#### Show hidden menu bar items below the menu bar

![Ice Bar](https://github.com/user-attachments/assets/f1429589-6186-4e1b-8aef-592219d49b9b)

#### Drag-and-drop interface to arrange menu bar items

![Menu Bar Layout](https://github.com/user-attachments/assets/095442ba-f2d0-4bb4-9632-91e26ef8d45b)

#### Customize the menu bar's appearance

![Menu Bar Appearance](https://github.com/user-attachments/assets/8c22c185-c3d2-49bb-971e-e1fc17df04b3)

#### Menu bar item search

![Menu Bar Item Search](https://github.com/user-attachments/assets/d1a7df3a-4989-4077-a0b1-8e7d5a1ba5b8)

#### Custom menu bar item spacing

![Menu Bar Item Spacing](https://github.com/user-attachments/assets/b196aa7e-184a-4d4c-b040-502f4aae40a6)

## License

Ice is available under the [GPL-3.0 license](LICENSE). Original work copyright Jordan Baird. The macOS 27 work is by the contributors named above. Its Accessibility enumeration is adapted from the GPL-3.0 [Thaw](https://github.com/thaw-app/Thaw) project.
