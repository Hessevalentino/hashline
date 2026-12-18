#!/bin/zsh
# Direct download from the website (ADR 0021): Release archive → export signed with Developer ID →
# notarize and staple the app → DMG signed with Developer ID → notarize and staple the DMG →
# appcast.xml signed with EdDSA → WEB-release/ = copy of WEB/ with download/Hashline.dmg and
# updates/appcast.xml, ready to upload to the web server (appcast.xml last).
# The DMG holds the HashlineWeb variant, which checks the appcast for new versions (ADR 0022).
# Usage: scripts/release-web.sh               (version and build come from Support/Info.plist)
#        scripts/release-web.sh --check-live  (after the upload: the server has this version)
# Release notes for the update window: docs/release-notes/<version>.md.
# The EdDSA private key is in the login keychain (Sparkle's default account).
# Notarization uses the App Store Connect API key, never in the repo:
#   ASC_KEY_ID, ASC_ISSUER_ID and ~/.appstoreconnect/private_keys/AuthKey_<ASC_KEY_ID>.p8
set -euo pipefail
ROOT=${0:A:h:h}
cd "$ROOT"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" Support/Info.plist)
BUILD=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" Support/Info.plist)
DD="$HOME/Library/Developer/Xcode/DerivedData/HashlineWeb"
OUT="$ROOT/build/web-release"
SITE="$ROOT/WEB-release"
ARCHIVE="$OUT/Hashline.xcarchive"
SITE_URL=https://hashline.hesse.works
APPCAST="$SITE/updates/appcast.xml"
NOTES="$ROOT/docs/release-notes/$VERSION.md"

if [[ "${1:-}" == "--check-live" ]]; then
  grep -qF "<sparkle:version>$BUILD</sparkle:version>" "$APPCAST" \
    || { echo "$APPCAST is not for build $BUILD" >&2; exit 1; }
  live=$(curl -fsS --max-time 20 "$SITE_URL/updates/appcast.xml") \
    || { echo "$SITE_URL/updates/appcast.xml is not available" >&2; exit 1; }
  [[ "$live" == "$(<"$APPCAST")" ]] || { echo "The appcast on the server differs from $APPCAST" >&2; exit 1; }
  live=$(curl -fsS --max-time 300 "$SITE_URL/download/Hashline.dmg" | shasum -a 256 | awk '{print $1}') \
    || { echo "$SITE_URL/download/Hashline.dmg is not available" >&2; exit 1; }
  [[ "$live" == "$(shasum -a 256 "$SITE/download/Hashline.dmg" | awk '{print $1}')" ]] \
    || { echo "The DMG on the server differs from WEB-release/" >&2; exit 1; }
  echo "OK: the server offers $VERSION ($BUILD); appcast and DMG match WEB-release/."
  exit 0
fi

# Sparkle compares build numbers: installed apps are never offered the same or a lower one.
answer=$(curl -sS --max-time 20 -w '\n%{http_code}' "$SITE_URL/updates/appcast.xml") || answer=$'\n000'
case "${answer##*$'\n'}" in
  200) published=$(print -r -- "$answer" | sed -n 's/.*<sparkle:version>\([0-9]*\)<.*/\1/p' | sort -n | tail -1)
       [[ -n "$published" ]] || { echo "No build number in the live appcast" >&2; exit 1; }
       (( BUILD > published )) || { echo "Build $BUILD is not higher than the published $published" >&2; exit 1; } ;;
  404) echo "No appcast on the server yet (the first release with updates)" ;;
  *)   echo "Cannot read $SITE_URL/updates/appcast.xml (HTTP ${answer##*$'\n'})" >&2; exit 1 ;;
esac
[[ -f "$NOTES" ]] || { echo "Missing release notes $NOTES" >&2; exit 1; }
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
xcodebuild archive -project Hashline.xcodeproj -scheme HashlineWeb -configuration Release \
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
scripts/check-variant.sh web "$APP"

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

# After stapling, which changes the DMG and so its signature.
echo "== Appcast"
TOOLS="$DD/SourcePackages/artifacts/sparkle/Sparkle/bin"
CAST="$OUT/appcast"
mkdir -p "$CAST"
cp "$DMG" "$CAST/Hashline.dmg"
cp "$NOTES" "$CAST/Hashline.md"
"$TOOLS/generate_appcast" --download-url-prefix "$SITE_URL/download/" --link "$SITE_URL/" \
  --embed-release-notes -o "$CAST/appcast.xml" "$CAST"
for expected in "<sparkle:version>$BUILD</sparkle:version>" \
    "<sparkle:shortVersionString>$VERSION</sparkle:shortVersionString>" \
    "url=\"$SITE_URL/download/Hashline.dmg\"" "length=\"$(stat -f %z "$DMG")\""; do
  grep -qF "$expected" "$CAST/appcast.xml" || { echo "appcast.xml lacks $expected" >&2; exit 1; }
done
[[ "$("$TOOLS/generate_keys" -p)" == "$(/usr/libexec/PlistBuddy -c "Print SUPublicEDKey" "$APP/Contents/Info.plist")" ]] \
  || { echo "The keychain key does not match SUPublicEDKey in the app" >&2; exit 1; }
SIGNATURE=$(sed -n 's/.*sparkle:edSignature="\([^"]*\)".*/\1/p' "$CAST/appcast.xml" | head -1)
"$TOOLS/sign_update" --verify "$DMG" "$SIGNATURE"

echo "== Website"
rm -rf "$SITE"
rsync -a --exclude .DS_Store "$ROOT/WEB/" "$SITE/"
mkdir -p "$SITE/download"
cp "$DMG" "$SITE/download/Hashline.dmg"
mkdir -p "$SITE/updates"
cp "$CAST/appcast.xml" "$APPCAST"
SIZE=$(stat -f %z "$DMG")
SHA=$(shasum -a 256 "$DMG" | awk '{print $1}')
print -r -- "$SHA  Hashline.dmg" > "$SITE/download/Hashline.dmg.sha256"
MB=$(python3 -c "print(f'{$SIZE/1_000_000:.1f}')")
# Elements marked data-dmg="version|build|size|sha256" get the DMG's values, in WEB/ and the copy.
# The English page (index.html) writes the size with a point, the Czech one (cs/) with a comma.
for f in "$ROOT"/WEB/index.html "$ROOT"/WEB/cs/index.html "$SITE"/index.html "$SITE"/cs/index.html; do
  [[ "$f" == */cs/index.html ]] && size=${MB/./,} || size=$MB
  sed -E -i '' -e "s|(data-dmg=\"version\">)[^<]*|\1$VERSION|g" -e "s|(data-dmg=\"build\">)[^<]*|\1$BUILD|g" \
    -e "s|(data-dmg=\"size\">)[^<]*|\1$size\&nbsp;MB|g" -e "s|(data-dmg=\"sha256\">)[^<]*|\1$SHA|g" "$f"
done
for f in "$SITE"/index.html "$SITE"/cs/index.html; do
  grep -q "data-dmg=\"sha256\">$SHA" "$f" || { echo "$f has no data-dmg values" >&2; exit 1; }
done
echo "Done: $SITE (download/Hashline.dmg, $MB MB, SHA-256 $SHA)"
echo "Upload WEB-release/ to the server, updates/appcast.xml last. Then: scripts/release-web.sh --check-live"
