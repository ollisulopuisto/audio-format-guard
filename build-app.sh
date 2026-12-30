#!/bin/bash
set -euo pipefail

app_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
build_root="${TMPDIR:-/tmp}/audio-format-guard-build"
version="26.12.02.2"
feed_url="https://ollisulopuisto.github.io/audio-format-guard/appcast.xml"
# Sparkle compares this number, so it must grow with every build people get: the commit's
# time in UTC, YYYYMMDDHHMM. The version can stay the same from one test version to the next.
build_number="$(TZ=UTC0 git -C "$app_root" show -s --format=%cd --date=format-local:%Y%m%d%H%M HEAD 2>/dev/null \
  || date -u +%Y%m%d%H%M)"
# From the release workflow; both are empty in a local build, which does not update itself.
sparkle_public_key="${SPARKLE_PUBLIC_KEY:-}"
test_build="${AFG_TEST_BUILD:-}"
universal=false
create_zip=false
output_dir=""

if [[ "${UNIVERSAL:-false}" == "true" || "${BUILD_UNIVERSAL:-false}" == "true" ]]; then
  universal=true
fi
if [[ "${CREATE_ZIP:-false}" == "true" ]]; then
  create_zip=true
fi

for arg in "$@"; do
  case "$arg" in
    --universal)
      universal=true
      ;;
    --zip)
      create_zip=true
      ;;
    *)
      if [[ -z "$output_dir" ]]; then
        output_dir="$arg"
      fi
      ;;
  esac
done

output_dir="${output_dir:-$app_root/dist}"
app_bundle="$output_dir/Audio Format Guard.app"

mkdir -p "$output_dir"

# build_binary SCRATCH_DIR: build into it and set binary_source.
build_binary() {
  local scratch="$1" arguments=(-c release)
  if [[ "$universal" == "true" ]]; then arguments+=(--arch arm64 --arch x86_64); fi
  mkdir -p "$scratch/module-cache"
  CLANG_MODULE_CACHE_PATH="$scratch/module-cache" \
    swift build --package-path "$app_root" --scratch-path "$scratch" "${arguments[@]}"
  binary_source="$(swift build --package-path "$app_root" --scratch-path "$scratch" \
    "${arguments[@]}" --show-bin-path)/AudioFormatGuard"
}

if [[ "$create_zip" == "true" ]]; then
  echo "Building the standalone executable, without Sparkle..."
  AFG_STANDALONE=1 build_binary "$build_root-standalone"
  cp "$binary_source" "$output_dir/AudioFormatGuard"
fi

echo "Building the app..."
build_binary "$build_root"
sparkle_source="$(find "$build_root/artifacts" -type d -path '*/macos-*/Sparkle.framework' -prune | head -n 1)"
if [[ -z "$sparkle_source" ]]; then
  echo "Sparkle.framework not found in $build_root/artifacts" >&2
  exit 1
fi

# From scratch: files left from an earlier build would break the signature.
rm -rf "$app_bundle"
mkdir -p "$app_bundle/Contents/MacOS" "$app_bundle/Contents/Resources" "$app_bundle/Contents/Frameworks"
cp "$binary_source" "$app_bundle/Contents/MacOS/AudioFormatGuard"
sparkle="$app_bundle/Contents/Frameworks/Sparkle.framework"
ditto "$sparkle_source" "$sparkle"
# The XPC services are only for sandboxed apps; this one is not.
rm -rf "$sparkle/XPCServices" "$sparkle/Versions/B/XPCServices"

if [[ -f "$app_root/Resources/AppIcon.icns" ]]; then
  cp "$app_root/Resources/AppIcon.icns" "$app_bundle/Contents/Resources/AppIcon.icns"
fi

# Ship the changelog so the What's New sheet can read it from the bundle.
if [[ -f "$app_root/CHANGELOG.md" ]]; then
  cp "$app_root/CHANGELOG.md" "$app_bundle/Contents/Resources/CHANGELOG.md"
fi

cat > "$app_bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Audio Format Guard</string>
  <key>CFBundleDisplayName</key><string>Audio Format Guard</string>
  <key>CFBundleIdentifier</key><string>fi.sulopuisto.audio-format-guard</string>
  <key>CFBundleExecutable</key><string>AudioFormatGuard</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleIconName</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>$build_number</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
  <key>AFGTestBuild</key><string>$test_build</string>
  <key>SUFeedURL</key><string>$feed_url</string>
  <key>SUPublicEDKey</key><string>$sparkle_public_key</string>
  <key>SUEnableAutomaticChecks</key><true/>
</dict>
</plist>
PLIST

sign_options=(--force --sign -)
if [[ -n "${APPLE_SIGNING_IDENTITY:-}" ]]; then
  sign_options=(--force --timestamp --options runtime --sign "$APPLE_SIGNING_IDENTITY")
fi
# Inside out and without --deep, as Sparkle asks: each piece before the one that seals it.
for piece in "$sparkle/Versions/B/Autoupdate" "$sparkle/Versions/B/Updater.app" "$sparkle" "$app_bundle"; do
  codesign "${sign_options[@]}" "$piece"
done
codesign --verify --deep --strict --verbose=2 "$app_bundle"
if [[ "$create_zip" == "true" ]]; then
  codesign "${sign_options[@]}" "$output_dir/AudioFormatGuard"
  codesign --verify --strict --verbose=2 "$output_dir/AudioFormatGuard"
fi

# The release workflow stores the credentials in this keychain when it has them.
if [[ -n "${NOTARY_KEYCHAIN:-}" ]]; then
  notary_zip="$build_root/notarization.zip"
  ditto -c -k --keepParent "$app_bundle" "$notary_zip"
  xcrun notarytool submit "$notary_zip" --keychain-profile ci-notary --keychain "$NOTARY_KEYCHAIN" --wait
  xcrun stapler staple "$app_bundle"
  xcrun stapler validate "$app_bundle"
fi

if [[ -f "$app_root/unquarantine.command" ]]; then
  cp "$app_root/unquarantine.command" "$output_dir/unquarantine.command"
  chmod +x "$output_dir/unquarantine.command"
fi

echo "Built bundle: $app_bundle"

if [[ "$create_zip" == "true" ]]; then
  staging_dir="${TMPDIR:-/tmp}/audio-format-guard-zip-staging"
  rm -rf "$staging_dir"
  mkdir -p "$staging_dir"
  ditto "$app_bundle" "$staging_dir/Audio Format Guard.app"
  if [[ -f "$app_root/unquarantine.command" ]]; then
    cp "$app_root/unquarantine.command" "$staging_dir/"
    chmod +x "$staging_dir/unquarantine.command"
  fi
  ditto -c -k --sequesterRsrc "$staging_dir" "$output_dir/AudioFormatGuard.zip"
  rm -rf "$staging_dir"
  echo "Built binary: $output_dir/AudioFormatGuard"
  echo "Built archive: $output_dir/AudioFormatGuard.zip"
fi
