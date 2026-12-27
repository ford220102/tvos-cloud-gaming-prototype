#!/usr/bin/env bash
# Builds only this native tvOS prototype; never installs or signs it.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodebuild >/dev/null || { echo "macOS/Xcode required" >&2; exit 2; }
out="$(mktemp -d)"
trap 'rm -rf -- "$out"' EXIT
xcodebuild -project CloudPlay.xcodeproj -scheme CloudPlay -sdk appletvos \
  -configuration Release -destination 'generic/platform=tvOS' -derivedDataPath "$out/build" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
app="$out/build/Build/Products/Release-appletvos/CloudPlay.app"
test -f "$app/CloudPlay" && test -f "$app/Info.plist"
mkdir -p "$out/Payload" dist
cp -R "$app" "$out/Payload/"
# Use ditto to keep bundle metadata and standard Payload directory.
ditto -c -k --sequesterRsrc --keepParent "$out/Payload" "$out/CloudPlay-tvOS-unsigned.ipa"
python3 - "$out/CloudPlay-tvOS-unsigned.ipa" <<'PY'
import plistlib,sys,zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    info=plistlib.loads(z.read('Payload/CloudPlay.app/Info.plist'))
    assert info['CFBundleIdentifier']=='net.ford220102.cloudplaylab'
    assert 'AppleTVOS' in info['CFBundleSupportedPlatforms'],info.get('CFBundleSupportedPlatforms')
    assert info['MinimumOSVersion'].split('.')[0]=='17'
    assert 'Payload/CloudPlay.app/CloudPlay' in z.namelist()
    assert not any('/_CodeSignature/' in name for name in z.namelist()),'unexpected signature'
print('tvOS unsigned package structure PASS')
PY
cp "$out/CloudPlay-tvOS-unsigned.ipa" dist/
shasum -a 256 dist/CloudPlay-tvOS-unsigned.ipa > dist/SHA256SUMS
echo "Unsigned IPA: dist/CloudPlay-tvOS-unsigned.ipa (requires signing)."
