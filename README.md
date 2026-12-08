# MacSideKeyMacro

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md)

<p align="center"><img src="Resources/AppIcon.svg" width="128" alt="App icon"></p>

**A mouse + keyboard macro tool for macOS: hold a mouse side button and the macro runs automatically.**

Its script syntax is **fully compatible with the “Simulated Keystrokes” feature of X-Mouse Button Control (XMBC) on Windows**, so scripts you already wrote in XMBC can be pasted here as-is. If you have never used XMBC, treat the script as a small “macro instruction text” and copy the examples below; the complete syntax is documented below.

| Use case | Description |
| --- | --- |
| Game combos / automation | Hold the side button to loop; release to stop immediately |
| Migrating macros from Windows | XMBC script syntax is 1:1 compatible; paste directly |
| Repeated clicks / key sequences | Describe every press, release, and millisecond wait in the script |

## Features

- **Side-button trigger**: the default is “hold to loop, release to stop”; releasing immediately aborts the run and releases every key and mouse button
  - Other modes: press once to run once / hold to loop and finish the current pass on release / click to toggle (click once to start, click again to stop)
  - “Click to toggle” is useful for mice whose side buttons only send a short click and do not expose a held state (for example, Logitech LIFT)
- Selectable side button: button 4 (side button 1), button 5 (side button 2), either of them, any extra mouse button, or click “Learn side button” and press the button you want. This adapts to mice that map side buttons to different numbers. You can also choose whether to intercept side-button events.
- The trigger card shows the “most recently detected mouse button” in real time, making it easy to confirm the side-button number on a new mouse.
- **Script library**: multiple scripts — new / duplicate / delete (with confirmation) / rename, and switch between them with a dropdown
  - Edits are auto-saved (0.35 s debounce); Cmd+S saves immediately; scripts persist across restarts
  - The old single-script configuration is migrated automatically to “Default Script”
- **Multilingual UI**: Simplified Chinese / Traditional Chinese / English. It follows the system by default and can be changed at any time in Settings → Language.
- Parses and displays the event count and total duration in real time; syntax errors are highlighted in red.
- Configurable default hold duration (used when a macro does not specify `{HOLDMS}`)
- Manual “Run Once / Stop” (Cmd+Enter) for timing adjustments

## Languages

The Language option in the Settings card has four choices:

| Option | Description |
| --- | --- |
| Follow System | Default. Selects automatically from the system's preferred language: `zh-Hant`/`zh-TW`/`zh-HK` → Traditional Chinese, other `zh` → Simplified Chinese, everything else → English |
| 简体中文 | Force Simplified Chinese |
| 繁體中文 | Force Traditional Chinese |
| English | Force English |

Changes take effect immediately (the whole window is redrawn) and are persisted for the next launch. “Follow System” takes effect on the next launch after the system language changes.

## Download and install

1. Download the latest `MacSideKeyMacro-<version>.dmg` from [Releases](../../releases).
2. Open the disk image and drag `MacSideKeyMacro` into Applications.
3. First launch: right-click the app → Open. If macOS says the app is damaged, run:
   ```bash
   xattr -dr com.apple.quarantine /Applications/MacSideKeyMacro.app
   ```
4. Choose a language in Settings → Language (it follows the system by default).
5. **Grant permission**: System Settings → Privacy & Security → Accessibility → “+” → add `MacSideKeyMacro` and enable it.
6. Back in the app, click “Refresh”. Once the indicator is green, you can use it.

> Release builds are signed with a stable certificate (not notarized), so the first launch may still require right-click → Open in Finder.
> After the first authorization, later updates keep the Accessibility permission. If you are upgrading from an older ad-hoc-signed build, you need to authorize once more.
> A `MacSideKeyMacro-macOS.zip` is also attached to each release (unzip it and drag the app into Applications the same way).

## Build from source

```bash
git clone https://github.com/git8e/MacSideKeyMacro.git
cd MacSideKeyMacro
swift build            # debug build
swift run sidekey-macro
```

Package it as a `.app` (the same way CI does):

```bash
./Scripts/package_app.sh          # produces dist/MacSideKeyMacro.app with AppIcon.icns
```

> CI reads the stable signing certificate from repository secrets and signs both the `.app` and the DMG, so users keep the Accessibility permission across updates.
> Local builds use ad-hoc signing by default (or an existing Developer ID identity); set `SIGN_IDENTITY` and `SIGNING_KEYCHAIN` to use a specific identity.

Or use `make`:

```bash
make app                          # package dist/MacSideKeyMacro.app
make dmg                          # also build dist/MacSideKeyMacro-<version>.dmg (drag-to-Applications installer)
make run                          # package and open the app
make test                         # run the parser self-test
```

The DMG uses the classic drag-to-Applications layout: the app on the left, an Applications shortcut on the right, an arrow background, and a custom volume icon.

The app icon is generated from `Resources/AppIcon.svg` (the source file is included in the repository under MIT). After editing the SVG, regenerate it with:

```bash
./Scripts/make_icon.sh           # SVG → PNG → crop transparent corners → iconset → AppIcon.icns
./Scripts/package_app.sh         # repackage the .app
```

> `qlmanage` renders SVGs on an opaque white background, which would produce a white border around the icon.
> `Scripts/fixalpha.swift` calculates the alpha from the geometry of the rounded rectangle in the SVG and crops everything outside the rounded corners to transparent.

Command-line self-test (no UI; validates the parser, run by CI):

```bash
swift build -c release
.build/release/sidekey-macro --self-test
```

## Macro syntax

| Syntax | Meaning |
| --- | --- |
| `{WAITMS:120}` | Wait 120 milliseconds (`{WAIT:n}` uses seconds) |
| `{HOLDMS:750}` | Hold the **next** key/click for 750 milliseconds (`{HOLD:n}` uses seconds) |
| `{LMB}` `{RMB}` `{MMB}` `{MB4}` `{MB5}` | Full click: down → hold → up |
| `{LMBD}` `{LMBU}` | Press down / release separately (same for RMB/MMB/MB4/MB5) |
| `s`, `=`, `,`, etc. | Press that key once (letters/numbers/US-layout punctuation); the hold duration comes from `{HOLDMS}`, otherwise from the default hold duration |
| `{VKC:24}` `{EXT:0}` | Send a raw virtual key code directly (XMBC-compatible) |
| `{SHIFT}` `{CTRL}` `{ALT}` `{CMD}` | Modifier keys, held until `{CLEAR}` |
| `{WAITMS:100-200}` | Random wait between 100 and 200 milliseconds |

Example — hold the left button for 120 ms, click the right button, hold the `=` key for 750 ms, then release the left button:

```
{LMBD}{WAITMS:120}{RMB}{HOLDMS:750}={WAITMS:350}{LMBU}
```

> Note: `{` and `}` are tag delimiters and cannot be typed as keys (the same is true in XMBC). Use `{VKC:keycode}` when you need them (`{` is 33, `}` is 30).
> Punctuation is mapped to the **US keyboard layout**; keys may differ on other layouts.

## Code structure

```
Sources/SideKeyMacro/
├── SideKeyMacroApp.swift   Entry point + AppDelegate (activates the window, releases keys on exit)
├── ContentView.swift       UI (permissions/trigger/manual control/language/script library)
├── Localization.swift      UI strings (Simplified Chinese / Traditional Chinese / English + Follow System)
├── AppModel.swift          Script library, settings, permissions, monitoring/trigger wiring, persistence
├── MacroScript.swift       Persistable script entries
├── MacroDSL.swift          Macro script parser (XMBC syntax)
├── MacroTypes.swift        Event model
├── MacroRunner.swift       Runner (absolute timeline scheduling, drift compensation, release on abort)
├── SideKeyMonitor.swift    CGEventTap side-button monitor
├── ScriptTextView.swift    Native NSTextView editor (stable focus)
├── InputEmitter.swift      Event injection + held-state registry (released on process exit)
├── SelfTest.swift          Command-line self-test (--self-test)
├── KeyCodeMap.swift        Key name ↔ CGKeyCode
├── Permissions.swift       Permission queries
└── DefaultMacro.swift      Default macro script
Resources/AppIcon.svg       Icon source (original, MIT)
Resources/AppIcon.icns      App icon generated from the SVG
Scripts/make_icon.sh        Regenerate the icon
Scripts/fixalpha.swift      Fix qlmanage's white background, crop transparent rounded corners
Scripts/package_app.sh      Package the .app (copy Info.plist and icon)
Scripts/import_signing_cert.sh Import the stable signing certificate into a temporary CI keychain
Scripts/make_dmg.sh         Build the DMG installer (drag-to-Applications layout)
Scripts/make_dmg_background.swift Draw the DMG background
Makefile                    build / app / dmg / run / test / clean
.github/workflows/build.yml CI: build + self-test + package (.app/.zip/.dmg) + stable signing + release
```

## Troubleshooting

- **A new mouse's side button does nothing**: different mice may assign side buttons numbers other than 3/4. Check “most recently detected” on the Trigger card and press the side button. If a number appears, click “Learn side button” to bind it automatically, or select “any extra mouse button”. If no number appears at all, the mouse is not reporting the side button as a mouse button (often because its driver maps it to browser forward/back or another keyboard shortcut).
- **Side buttons do not work on some mice in certain modes**: some mice do not report side buttons over Bluetooth. Try a 2.4 GHz or wired connection, or pair the mouse again.
- **The side button only “clicks” and holding does nothing**: on some mice (the Logitech LIFT side button is a known example), the firmware only sends a short click pulse and does not expose a held state, so “hold to loop” starts and stops immediately. Change the trigger mode to “Click to toggle”: click once to start the loop, click again to stop.
- **The UI language did not change**: language changes take effect immediately. If you use “Follow System” and the system language changed, restart the app.
- **Accessibility permission is requested again after an update**: release builds use a stable certificate, so updates normally keep the Accessibility permission. If it still happens, make sure both the old and new versions came from this repository's Releases; upgrading from an older ad-hoc-signed build requires authorizing once more. Remove the old entry from Accessibility, then add `/Applications/MacSideKeyMacro.app` again.

## Notes

- In hold-style modes, releasing the side button cancels the current task immediately; the runner releases every mouse button and key it pressed to avoid stuck keys. In “click to toggle” mode, click the side button again to stop.
- If the process is force-killed, the fallback registered with `atexit` releases all held inputs.
- Timing uses an absolute timeline (monotonic clock + wake-at-deadline), so it does not drift as individual event injections take time.

## Disclaimer

This is an independent implementation. It is not affiliated with X-Mouse Button Control or its author; it only supports the same script syntax. Follow the terms of service of the games you play. Use at your own risk.

## License

MIT
