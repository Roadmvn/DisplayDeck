# Installation

## From a release

1. Download [DisplayDeck.dmg](https://github.com/Roadmvn/DisplayDeck/releases/latest/download/DisplayDeck.dmg).
2. Open it and drag **DisplayDeck** into **Applications**.
3. Launch DisplayDeck. It has no Dock icon and only lives in the menu bar.

Each release also ships `DisplayDeck.dmg.sha256` to check the download:

```sh
shasum -a 256 -c DisplayDeck.dmg.sha256
```

### First launch

The app is signed ad hoc and not notarized by Apple, so macOS blocks it the first time:

1. Launch DisplayDeck once and dismiss the warning.
2. Open **System Settings → Privacy & Security** and click **Open Anyway** next to the DisplayDeck message.

Or from a terminal:

```sh
xattr -dr com.apple.quarantine /Applications/DisplayDeck.app
```

### Uninstall

Quit DisplayDeck from its menu, then delete `/Applications/DisplayDeck.app`.

## Building from source

Requires the Xcode command line tools (Swift 6). Building the DMG also needs [dmgbuild](https://github.com/dmgbuild/dmgbuild), which lays out the install window: `brew install pipx && pipx install dmgbuild`.

```sh
./scripts/build-app.sh   # universal build with a separate development identity
open "build/DisplayDeck Dev.app"
./scripts/make-dmg.sh    # builds the distribution app in a temporary directory
./scripts/verify-bundle.sh
```

DisplayDeck Dev uses `com.roadmvn.DisplayDeck.dev` and keeps its own privacy entry and preferences. Run only one copy while testing the keyboard. Older checkouts may have left `build/DisplayDeck.app` behind. Launch the installed app from Applications for daily use.

Both scripts sign ad hoc by default. To use an existing Apple signing identity, set `DISPLAYDECK_SIGN_IDENTITY` to its name or fingerprint before building. Use the same identity and bundle identifier for successive builds. An unavailable identity fails the build. Switching from ad hoc signing requires a fresh permission grant.

For a quick debug build, run `swift build` then `.build/debug/DisplayDeck`.
