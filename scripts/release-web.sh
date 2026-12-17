#!/bin/zsh
# Direct download from the website (ADR 0021): Release archive → export signed with Developer ID →
# notarize and staple the app → DMG signed with Developer ID → notarize and staple the DMG →
# WEB-release/ = copy of WEB/ with download/Hashline.dmg, ready to upload to the web server.
# The DMG build is the same app as in the Mac App Store and does not check for updates.
# Usage: scripts/release-web.sh            (version and build come from Support/Info.plist)
# Notarization uses the App Store Connect API key, never in the repo:
#   ASC_KEY_ID, ASC_ISSUER_ID and ~/.appstoreconnect/private_keys/AuthKey_<ASC_KEY_ID>.p8
set -euo pipefail
ROOT=${0:A:h:h}
cd "$ROOT"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" Support/Info.plist)
BUILD=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" Support/Info.plist)
DD="$HOME/Library/Developer/Xcode/DerivedData/Hashline"
OUT="$ROOT/build/web-release"
SITE="$ROOT/WEB-release"
ARCHIVE="$OUT/Hashline.xcarchive"
TEAM=$(grep -m1 'DEVELOPMENT_TEAM:' project.yml | awk '{print $2}')
KEY_ID=${ASC_KEY_ID:?set ASC_KEY_ID (App Store Connect API key ID)}
ISSUER=${ASC_ISSUER_ID:?set ASC_ISSUER_ID (App Store Connect issuer ID)}
KEY="$HOME/.appstoreconnect/private_keys/AuthKey_$KEY_ID.p8"
[[ -f "$KEY" ]] || { echo "Missing $KEY" >&2; exit 1; }
AUTH=(-allowProvisioningUpdates -authenticationKeyPath "$KEY" -authenticationKeyID "$KEY_ID"
      -authenticationKeyIssuerID "$ISSUER")
# SHA-1 of the team's Developer ID Application certificate: unambiguous even with several in the keychain.
IDENTITY=$(security find-identity -v -p codesigning | awk -v t="($TEAM)" '!f && /Developer ID Application/ && index($0, t) {print $2; f=1}')
[[ -n "$IDENTITY" ]] || { echo "No Developer ID Application certificate for team $TEAM in the keychain" >&2; exit 1; }
echo "Hashline $VERSION ($BUILD) for direct download"

# The Quick Look extension carries the app's version (same as scripts/release.sh).
for key value in CFBundleShortVersionString "$VERSION" CFBundleVersion "$BUILD"; do
  /usr/libexec/PlistBuddy -c "Set $key $value" Support/QuickLook-Info.plist
done

retry() {  # retry <attempts> <command…>: notarization tickets and disk images are sometimes not ready yet
  local n=$1 i; shift
  for i in {1..$n}; do
    "$@" && return 0
    (( i < n )) && { echo "Retry $i/$((n - 1)) in 20 s: $*" >&2; /bin/sleep 20; }
  done
  return 1
}

notarize() {  # notarize <file>: submit, wait, fail with Apple's log unless Accepted
  local result state id
  result=$(xcrun notarytool submit "$1" --key "$KEY" --key-id "$KEY_ID" --issuer "$ISSUER" \
    --wait --timeout 1h --output-format json) || true
  state=$(print -r -- "$result" | python3 -c 'import json,sys
try: print(json.load(sys.stdin).get("status", ""))
except Exception: print("")')
  id=$(print -r -- "$result" | python3 -c 'import json,sys
try: print(json.load(sys.stdin).get("id", ""))
except Exception: print("")')
  echo "Notarization of ${1:t}: ${state:-no answer} (${id:-no id})"
  if [[ "$state" != "Accepted" ]]; then
    print -r -- "$result" >&2
    [[ -n "$id" ]] && xcrun notarytool log "$id" --key "$KEY" --key-id "$KEY_ID" --issuer "$ISSUER" >&2
    exit 1
  fi
}

echo "== Archive"
xcodegen generate >/dev/null
rm -rf "$OUT"; mkdir -p "$OUT"
xcodebuild archive -project Hashline.xcodeproj -scheme Hashline -configuration Release \
  -destination "generic/platform=macOS" -derivedDataPath "$DD" -archivePath "$ARCHIVE" "${AUTH[@]}" \
  > "$OUT/archive.log" 2>&1 || { grep -E "error:" "$OUT/archive.log" | head -20; exit 1; }

echo "== Export (Developer ID)"
cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>developer-id</string>
  <key>destination</key><string>export</string>
  <key>teamID</key><string>$TEAM</string>
  <key>signingStyle</key><string>automatic</string>
</dict>
</plist>
PLIST
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$OUT/ExportOptions.plist" \
  -exportPath "$OUT/export" "${AUTH[@]}" > "$OUT/export.log" 2>&1 \
  || { grep -iE "error" "$OUT/export.log" | head -20; exit 1; }
APP="$OUT/export/Hashline.app"
codesign --verify --deep --strict "$APP"
[[ "$(codesign -dvv "$APP" 2>&1)" == *"Authority=Developer ID Application"* ]] \
  || { echo "App is not signed with Developer ID" >&2; exit 1; }

echo "== Notarize app"
ditto -c -k --keepParent "$APP" "$OUT/Hashline.zip"
notarize "$OUT/Hashline.zip"
retry 5 xcrun stapler staple "$APP"

echo "== DMG"
STAGE="$OUT/dmg"; mkdir -p "$STAGE"
ditto "$APP" "$STAGE/Hashline.app"
ln -s /Applications "$STAGE/Applications"
DMG="$OUT/Hashline.dmg"
retry 3 hdiutil create -volname "Hashline $VERSION" -srcfolder "$STAGE" -fs HFS+ -format UDZO \
  -imagekey zlib-level=9 -ov "$DMG" >/dev/null
codesign --sign "$IDENTITY" --timestamp "$DMG"
notarize "$DMG"
retry 5 xcrun stapler staple "$DMG"

echo "== Gatekeeper"
spctl --assess --type execute -vv "$APP"
spctl --assess --type open --context context:primary-signature -vv "$DMG"
xcrun stapler validate "$DMG"
# The app as users get it: from the mounted DMG, with quarantine-free Gatekeeper check.
MNT=$(mktemp -d "$OUT/mnt.XXXX")
hdiutil attach "$DMG" -nobrowse -readonly -mountpoint "$MNT" >/dev/null
trap 'hdiutil detach "$MNT" -quiet 2>/dev/null || true' EXIT
spctl --assess --type execute -vv "$MNT/Hashline.app"
xcrun stapler validate "$MNT/Hashline.app"
hdiutil detach "$MNT" -quiet; trap - EXIT

echo "== Website"
rm -rf "$SITE"
rsync -a --exclude .DS_Store "$ROOT/WEB/" "$SITE/"
mkdir -p "$SITE/download"
cp "$DMG" "$SITE/download/Hashline.dmg"
SIZE=$(stat -f %z "$DMG")
SHA=$(shasum -a 256 "$DMG" | awk '{print $1}')
print -r -- "$SHA  Hashline.dmg" > "$SITE/download/Hashline.dmg.sha256"
MB=$(python3 -c "print(f'{$SIZE/1_000_000:.1f}'.replace('.', ','))")
# Elements marked data-dmg="version|build|size|sha256" get the DMG's values, in WEB/ and the copy.
for f in "$ROOT"/WEB/index.html "$SITE"/index.html; do
  sed -E -i '' -e "s|(data-dmg=\"version\">)[^<]*|\1$VERSION|g" -e "s|(data-dmg=\"build\">)[^<]*|\1$BUILD|g" \
    -e "s|(data-dmg=\"size\">)[^<]*|\1$MB\&nbsp;MB|g" -e "s|(data-dmg=\"sha256\">)[^<]*|\1$SHA|g" "$f"
done
grep -q "data-dmg=\"sha256\">$SHA" "$SITE/index.html" || { echo "index.html has no data-dmg values" >&2; exit 1; }
echo "Done: $SITE (download/Hashline.dmg, $MB MB, SHA-256 $SHA)"
