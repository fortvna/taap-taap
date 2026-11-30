# Taap Taap

A reaction arcade for **iPhone, iPad, and native macOS**. Chase the bright square, build a combo, and catch power-ups as the board gets faster.

**Upstream releases.** [Download the original apps from Releases](https://github.com/fortvna/taap-taap/releases) — universal Mac preview, iPhone/iPad package requiring your own signing, and an Xcode simulator app. [Installation instructions](docs/DOWNLOADS.md). The Mac preview is not notarized; the iOS IPA is unsigned.

<p>
  <img src="docs/previews/studio.png" width="240" alt="Studio theme on iPhone">
  <img src="docs/previews/sakura.png" width="240" alt="Sakura theme on iPhone">
  <img src="docs/previews/cyber.png" width="240" alt="Cyber theme on iPhone">
</p>

Theme previews from the previous 4×4 layout; the current game uses 24 squares. [Design notes and skill references](docs/DESIGN.md).

## Play your way

- **Classic:** three starting lives; survive as long as you can.
- **Rush:** a 60-second score attack. Misses break your combo, but do not end the run.
- **Zen:** untimed practice without losing lives. Pause and choose “Finish practice & save” to record a session.

The board has **four columns and six rows (24 squares)** in every mode. Landscape windows arrange the same 24 squares as six columns by four rows so the board stays visible.

Every target starts with a **five-second** window. Each hit or expired target multiplies the next window by **0.95**, down to **0.45 seconds** (one second in Zen). Correct taps move the light immediately; letting the timer expire moves it automatically and applies a penalty. The target always moves to a different square.

Earn **100 points + up to 50 reaction points**, multiplied by your current combo. Every five consecutive hits adds a multiplier, capped at **8×**. A miss resets the combo while keeping points already earned.

After every eight successful hits, the next target carries an equally likely collectible from the mode's available pool:

| Item | Effect |
| --- | --- |
| Extra life | Adds a heart, up to five. Classic only. |
| Slow motion | Targets count down at half speed for five real seconds. The Rush clock keeps running. Collecting again refreshes the effect. |
| Shield | Protects lives and combo from one mistake or timeout. Does not stack. |

Collectibles expire with their target. Sessions pause when the app becomes inactive or the board changes between four and six columns; resume explicitly when ready. Leaving an unfinished run discards its score. Replays count as new games.

## Three visual themes

Open Settings on the home screen to change the theme or sound effects. Your preferences and current player are saved on the device.

- **Studio (default):** blue and white, soft depth, rounded tiles, minimal ornament.
- **Sakura:** original anime/Japanese-inspired art direction, pink petals, an ink palette, manga sunburst, and outlined panels.
- **Cyber:** cyan/magenta neon, angular tiles, skyline graphics, and a retro perspective grid.

The themes cover the home screen, board, controls, player creation, pause, leaderboard, and results. Artwork is drawn in SwiftUI, so it stays sharp on Retina displays without downloads. Targets have a distinct symbol, border, and timer; color is not the only cue. Hit effects respect Reduce Motion. Hits play a rising chime. Misses play a lower, descending tone. Devices with haptic hardware also give a crisp impact or an error pattern. The iPad mini uses sound and visual feedback.

Local profiles and older leaderboard data are preserved. Leaderboards are filtered by mode; old scores appear under Classic with a Legacy label because the scoring rules changed. Data is stored locally, without accounts or cloud sync.

## Play on iPad mini

The iPad mini edition includes a Swift Playground application. Unzip the playground archive in Files, open **Taap Taap.swiftpm** in the Swift Playground app, and tap **Run**. Use a version of Swift Playground that supports iPadOS 17 APIs. The game stores profiles and scores on the device.

The playfield measures the available window after the controls and text have been laid out. Tiles are square with a minimum side of 44 points. The board rotates to six columns in landscape. Tap **Resume** when you are ready to continue. Narrow windows stack the score and board, and larger text can scroll when it needs more height.

To rebuild the playground archive from this source, run `python3 scripts/package_ipad_playground.py`. The ZIP appears in `dist/`.

For an installable IPA for a registered iPad mini, run the **Build iPad IPA** GitHub Actions workflow with **ad-hoc** signing. [Signing setup and artifact downloads](docs/DOWNLOADS.md#build-an-ipad-ipa-with-github-actions).

For a signed standalone installation on a physical iPad, use the Xcode instructions below, select the TaapTaap scheme and your connected iPad mini, then press Run.

## Build and run

Requires **Xcode 16+**, Swift 6, and [XcodeGen](https://github.com/yonaskolb/XcodeGen). Deployment targets: iOS/iPadOS 17 and macOS 14.

```sh
brew install xcodegen
./scripts/setup_xcode.sh
```

Choose the **TaapTaap** scheme for iPhone/iPad, or **TaapTaapMac** for native macOS. For physical devices, select your signing team in Xcode. The project is generated from `project.yml`; do not edit or commit the generated `.xcodeproj`.

```sh
make test       # Core tests (also supported on Linux with Swift 6)
make build-ios  # Unsigned iPhone/iPad simulator build
make build-mac  # Unsigned native macOS build
```

Touch or click the bright tile. Hardware keyboard controls follow the board rows. Portrait uses **1234 / QWER / ASDF / ZXCV / 5678 / TYUI** and landscape uses **123456 / QWERTY / ASDFGH / ZXCVBN**. **Space** pauses/resumes. The board adapts to portrait, landscape, iPad split views, and resizable Mac windows. Large layouts show a side panel with the power-up guide.

## Validation

GitHub Actions runs core tests, builds both Apple apps, and exercises all themes, gameplay, pause/resume, and landscape on iPhone, iPad, and iPad mini (A17 Pro) simulators. Screenshots and test result bundles are uploaded as the `apple-ui-results-iPhone` and `apple-ui-results-iPad` artifacts.

The core tests cover score accumulation, combo caps, acceleration, expired taps, timer catch-up, all power-ups, pause/resume, mode end conditions, restart, and legacy persistence. Review simulator screenshots and run the [device checklist](docs/DESIGN.md) on real hardware, particularly Dynamic Type, VoiceOver, haptics, and reaction timing. Apple distribution signing, notarization, and App Store submission require developer credentials.

The **Publish app downloads** workflow builds Release packages, checks Mac signing and launch, verifies CPU architectures, and publishes assets with checksums. Run it manually on `main` with a new version tag, or push a `v*` tag. Tags containing a suffix (such as `v2.0.0-preview.1`) publish as prereleases. Existing releases are never overwritten by the workflow. Build the same packages locally with `bash scripts/package_apps.sh` after generating the Xcode project.

## Structure

- `Sources/TaapTaapCore`: platform-independent rules, models, persistence.
- `TaapTaapiOS`: shared SwiftUI app, themes, and view models for all Apple targets.
- `Tests/TaapTaapCoreTests`: deterministic Swift Testing coverage.
- `Tests/TaapTaapUITests`: simulator interaction checks and screenshots.
- `docs/DESIGN.md`: art direction, balancing rationale, skill references, and playtest checklist.
