# Download and install

Download the app assets from [GitHub Releases](https://github.com/fortvna/taap-taap/releases). Expand **Assets** under the release. GitHub's automatic “Source code” archives contain the project, not an app.

## Mac (macOS 14 or newer)

Download **TaapTaap-macOS-universal.zip**, unzip it, and drag **TaapTaap.app** to Applications. It supports both Apple Silicon and Intel Macs.

This preview is ad-hoc signed, not Developer ID signed or notarized. macOS may block the first launch. If you trust this release, attempt to open it, then use **System Settings → Privacy & Security → Open Anyway** and follow the confirmation prompt. Do not disable Gatekeeper globally. Managed Macs may disallow this preview.

## iPhone and iPad (iOS/iPadOS 17 or newer)

**TaapTaap-iOS-iPadOS-unsigned.ipa** is a device app package for developers who will sign it themselves. It cannot be installed by tapping the download. A valid signing identity and provisioning profile are required; no Apple distribution credentials are bundled.

To run on your own device with Xcode: clone the release tag, install XcodeGen, run `./scripts/setup_xcode.sh`, choose the **TaapTaap** scheme, select your Apple signing team and connected device, then Run. Xcode personal-team provisioning is subject to Apple's limits. TestFlight/App Store distribution requires Apple Developer Program signing and App Store Connect setup.

## Build an iPad IPA with GitHub Actions

**Build iPad IPA** uploads an artifact on pull requests to `main` and on pushes to `main`. These runs produce a Release build for physical devices that you can sign yourself. To request another build, open **Actions → Build iPad IPA → Run workflow**, choose the branch and package type, then run it. GitHub enables this button once the workflow is on the default branch.

For a signed IPA that installs on a registered iPad mini, choose **ad-hoc**. First register the iPad's UDID in your Apple Developer account. Create an explicit App ID and an iOS Ad Hoc profile (Apple also calls this **Release Testing**) that includes that device and your Apple Distribution certificate. The workflow reads the team and bundle identifier from the profile. To update an existing installation, use its original team and bundle identifier.

Add these repository secrets under **Settings → Secrets and variables → Actions**. Dispatch signed builds from a trusted branch.

| Secret | Value |
| --- | --- |
| `IOS_DISTRIBUTION_P12_BASE64` | Base64 of a password-protected Apple Distribution certificate export (.p12) containing the private key. |
| `IOS_DISTRIBUTION_P12_PASSWORD` | Password used to export the .p12. |
| `IOS_ADHOC_PROFILE_BASE64` | Base64 of the matching .mobileprovision file. |

With GitHub CLI authenticated to your repo, these commands accept the secrets locally. The password command prompts for hidden input.

```sh
base64 < distribution.p12 | gh secret set IOS_DISTRIBUTION_P12_BASE64
gh secret set IOS_DISTRIBUTION_P12_PASSWORD
base64 < ipad.mobileprovision | gh secret set IOS_ADHOC_PROFILE_BASE64
```

Open the completed run and download **TaapTaap-iPad-ad-hoc** or **TaapTaap-iPad-unsigned** under **Artifacts**. Unzip it and run `shasum -a 256 -c SHA256SUMS.txt` in the extracted folder. To install the signed IPA, connect the registered iPad to a Mac and drag the IPA onto the device in Apple Configurator. The automatic unsigned build requires signing before installation.

## iPhone/iPad Simulator on a Mac

Download **TaapTaap-iOS-Simulator.zip**, unzip it, and boot an iOS 17+ simulator in Xcode. Drag the extracted app into the simulator, or run:

```sh
xcrun simctl install booted /path/to/TaapTaap.app
xcrun simctl launch booted com.fortvna.taaptaap
```

The simulator package includes Apple Silicon and Intel architectures. It does not run directly on an iPhone or iPad.

## Verify downloads

Download all assets into one folder, then run `shasum -a 256 -c SHA256SUMS.txt` there. Each app and `INSTALL.md` should report `OK`.
