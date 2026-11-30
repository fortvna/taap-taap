#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

signing=${1:-unsigned}
case "$signing" in
  unsigned) ;;
  ad-hoc)
    : "${IOS_DISTRIBUTION_P12_BASE64:?Set IOS_DISTRIBUTION_P12_BASE64 to a base64-encoded Apple Distribution certificate and private key}"
    : "${IOS_DISTRIBUTION_P12_PASSWORD:?Set IOS_DISTRIBUTION_P12_PASSWORD to the p12 password}"
    : "${IOS_ADHOC_PROFILE_BASE64:?Set IOS_ADHOC_PROFILE_BASE64 to a base64-encoded ad hoc provisioning profile}"
    ;;
  *) echo "Usage: bash scripts/build_ipa.sh [unsigned|ad-hoc]" >&2; exit 2 ;;
esac

umask 077
build_root=$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/taap-ipa.XXXXXX")
keychain="$build_root/signing.keychain-db"
installed_profile=
original_keychains=()
cleanup() {
  if [[ -e "$keychain" ]]; then
    if (( ${#original_keychains[@]} )); then
      security list-keychains -d user -s "${original_keychains[@]}" || true
    fi
    security delete-keychain "$keychain" || true
  fi
  if [[ -n "$installed_profile" ]]; then rm -f "$installed_profile"; fi
  rm -rf "$build_root"
}
trap cleanup EXIT

project=(-project TaapTaap.xcodeproj -scheme TaapTaap -configuration Release
         -destination 'generic/platform=iOS' -derivedDataPath "$build_root/derived")
if [[ "$signing" == unsigned ]]; then
  xcodebuild -quiet "${project[@]}" CODE_SIGNING_ALLOWED=NO build
  app="$build_root/derived/Build/Products/Release-iphoneos/TaapTaap.app"
  mkdir -p "$build_root/Payload"
  ditto "$app" "$build_root/Payload/TaapTaap.app"
  ditto -c -k --keepParent "$build_root/Payload" "$build_root/device.ipa"
else
  printf '%s' "$IOS_DISTRIBUTION_P12_BASE64" | base64 -D > "$build_root/identity.p12"
  printf '%s' "$IOS_ADHOC_PROFILE_BASE64" | base64 -D > "$build_root/profile.mobileprovision"
  security cms -D -i "$build_root/profile.mobileprovision" > "$build_root/profile.plist"
  python3 scripts/ipa_profile.py "$build_root/profile.plist" "$build_root/ExportOptions.plist"
  plist=/usr/libexec/PlistBuddy
  uuid=$("$plist" -c 'Print :UUID' "$build_root/profile.plist")
  team=$("$plist" -c 'Print :teamID' "$build_root/ExportOptions.plist")
  app_id=$("$plist" -c 'Print :Entitlements:application-identifier' "$build_root/profile.plist")
  bundle_id=${app_id#*.}

  while IFS= read -r path; do
    original_keychains+=("$path")
  done < <(security list-keychains -d user | sed -E 's/^[[:space:]]*"//; s/"[[:space:]]*$//')
  keychain_password=$(openssl rand -hex 32)
  security create-keychain -p "$keychain_password" "$keychain"
  security set-keychain-settings -lut 3600 "$keychain"
  security unlock-keychain -p "$keychain_password" "$keychain"
  security import "$build_root/identity.p12" -k "$keychain" -P "$IOS_DISTRIBUTION_P12_PASSWORD" -T /usr/bin/codesign
  security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$keychain_password" "$keychain" >/dev/null
  security list-keychains -d user -s "$keychain" "${original_keychains[@]}"
  unset IOS_DISTRIBUTION_P12_BASE64 IOS_DISTRIBUTION_P12_PASSWORD IOS_ADHOC_PROFILE_BASE64 keychain_password

  profile_dir="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
  mkdir -p "$profile_dir"
  if [[ ! -e "$profile_dir/$uuid.mobileprovision" ]]; then
    installed_profile="$profile_dir/$uuid.mobileprovision"
    cp "$build_root/profile.mobileprovision" "$installed_profile"
  fi
  xcodebuild -quiet "${project[@]}" -archivePath "$build_root/TaapTaap.xcarchive" \
    CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="Apple Distribution" DEVELOPMENT_TEAM="$team" \
    PRODUCT_BUNDLE_IDENTIFIER="$bundle_id" PROVISIONING_PROFILE_SPECIFIER="$uuid" archive
  xcodebuild -quiet -exportArchive -archivePath "$build_root/TaapTaap.xcarchive" \
    -exportPath "$build_root/export" -exportOptionsPlist "$build_root/ExportOptions.plist"
  exported=("$build_root/export/"*.ipa)
  [[ ${#exported[@]} -eq 1 && -f "${exported[0]}" ]]
  mv "${exported[0]}" "$build_root/device.ipa"
fi

# Validate the actual archive that will be uploaded.
ditto -x -k "$build_root/device.ipa" "$build_root/verify"
app="$build_root/verify/Payload/TaapTaap.app"
lipo "$app/TaapTaap" -verify_arch arm64
python3 - "$app/Info.plist" <<'PY'
import plistlib
import sys

with open(sys.argv[1], "rb") as source:
    info = plistlib.load(source)
if "iPhoneOS" not in info["CFBundleSupportedPlatforms"] or 2 not in info["UIDeviceFamily"]:
    raise SystemExit("Expected a physical-device app that supports iPad")
PY
if [[ "$signing" == ad-hoc ]]; then
  codesign --verify --deep --strict --verbose=2 "$app"
  security cms -D -i "$app/embedded.mobileprovision" > "$build_root/embedded.plist"
  [[ "$("$plist" -c 'Print :UUID' "$build_root/embedded.plist")" == "$uuid" ]]
  [[ "$("$plist" -c 'Print :CFBundleIdentifier' "$app/Info.plist")" == "$bundle_id" ]]
fi
mkdir -p dist
mv "$build_root/device.ipa" "dist/TaapTaap-iOS-iPadOS-$signing.ipa"
