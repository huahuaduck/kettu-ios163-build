#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
xcodebuild -version
if ! xcodebuild -showComponent MetalToolchain | grep -q 'Status: installed'; then
  xcodebuild -downloadComponent MetalToolchain
fi
if ! xcodebuild -project Kettu.xcodeproj -scheme Kettu -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$work/DerivedData" \
  -skipMacroValidation -skipPackagePluginValidation \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_STYLE=Manual PROVISIONING_PROFILE_SPECIFIER="" \
  build > "$work/build.log" 2>&1; then
  grep -E 'error:|fatal error:|BUILD FAILED' "$work/build.log" | sort -u | head -100 || true
  tail -25 "$work/build.log"
  exit 1
fi
out="$PWD/ipa-output"
mkdir -p "$out" "$work/Payload"
app="$work/Payload/Kettu.app"
cp -a "$work/DerivedData/Build/Products/Release-iphoneos/Kettu.app" "$app"
for bundle in "$app" "$app"/PlugIns/*.appex; do
  test -d "$bundle" || continue
  plutil -extract MinimumOSVersion raw "$bundle/Info.plist"
  binary=$(plutil -extract CFBundleExecutable raw "$bundle/Info.plist")
  xcrun vtool -show-build "$bundle/$binary"
done
cd "$work"
zip -qry "$out/Kettu-iOS16.3-full-unsigned.ipa" Payload
zip -qry "$out/Kettu-iOS16.3-sideload.ipa" Payload -x 'Payload/Kettu.app/PlugIns/*'
shasum -a 256 "$out"/*.ipa
