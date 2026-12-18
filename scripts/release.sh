#!/bin/zsh
# Release to the Mac App Store (ADR 0020): Release archive → export signed with Apple Distribution →
# upload to App Store Connect → commit and tag. Submitting the build for review happens in App Store
# Connect (What's New, then Add for Review).
# Usage: scripts/release.sh <version> <build> [--export-only]
#   --export-only builds the signed .pkg in build/release without uploading, committing or tagging.
# The version must match CFBundleShortVersionString/CFBundleVersion in Support/Info.plist;
# the Quick Look extension gets the same version.
# App Store Connect API key (Users and Access ▸ Integrations), never in the repo:
#   ASC_KEY_ID, ASC_ISSUER_ID and ~/.appstoreconnect/private_keys/AuthKey_<ASC_KEY_ID>.p8
set -euo pipefail
ROOT=${0:A:h:h}
cd "$ROOT"
VERSION=${1:?version, e.g. 0.4.0}; BUILD=${2:?build number}
EXPORT_ONLY=$([[ "${3:-}" == "--export-only" ]] && echo 1 || echo 0)
DD="$HOME/Library/Developer/Xcode/DerivedData/Hashline"
OUT="$ROOT/build/release"
ARCHIVE="$OUT/Hashline.xcarchive"
TEAM=$(grep -m1 'DEVELOPMENT_TEAM:' project.yml | awk '{print $2}')
KEY_ID=${ASC_KEY_ID:?set ASC_KEY_ID (App Store Connect API key ID)}
ISSUER=${ASC_ISSUER_ID:?set ASC_ISSUER_ID (App Store Connect issuer ID)}
KEY="$HOME/.appstoreconnect/private_keys/AuthKey_$KEY_ID.p8"
[[ -f "$KEY" ]] || { echo "Missing $KEY" >&2; exit 1; }
AUTH=(-allowProvisioningUpdates -authenticationKeyPath "$KEY" -authenticationKeyID "$KEY_ID"
      -authenticationKeyIssuerID "$ISSUER")

plist_version=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" Support/Info.plist)
plist_build=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" Support/Info.plist)
[[ "$plist_version" == "$VERSION" && "$plist_build" == "$BUILD" ]] || {
  echo "Info.plist has $plist_version ($plist_build); set it to $VERSION ($BUILD) first." >&2; exit 1; }
# App Store Connect warns (90473) when the Quick Look extension's version differs from the app's.
for key value in CFBundleShortVersionString "$VERSION" CFBundleVersion "$BUILD"; do
  /usr/libexec/PlistBuddy -c "Set $key $value" Support/QuickLook-Info.plist
done

echo "== Archive"
xcodegen generate >/dev/null
rm -rf "$OUT"; mkdir -p "$OUT"
xcodebuild archive -project Hashline.xcodeproj -scheme Hashline -configuration Release \
  -destination "generic/platform=macOS" -derivedDataPath "$DD" -archivePath "$ARCHIVE" "${AUTH[@]}" \
  > "$OUT/archive.log" 2>&1 || { grep -E ": error:|error:" "$OUT/archive.log" | head -20; exit 1; }

echo "== No updater in the App Store build (ADR 0022)"
scripts/check-variant.sh appstore "$ARCHIVE/Products/Applications/Hashline.app"

echo "== Export"
DESTINATION=$([[ $EXPORT_ONLY == 1 ]] && echo export || echo upload)
cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>$DESTINATION</string>
  <key>teamID</key><string>$TEAM</string>
  <key>signingStyle</key><string>automatic</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict>
</plist>
PLIST
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$OUT/ExportOptions.plist" \
  -exportPath "$OUT/export" "${AUTH[@]}" > "$OUT/export.log" 2>&1 \
  || { grep -iE "error" "$OUT/export.log" | head -20; exit 1; }

if [[ $EXPORT_ONLY == 1 ]]; then
  PKG=$(ls "$OUT"/export/*.pkg)
  pkgutil --check-signature "$PKG" | head -4
  echo "Exported $PKG (not uploaded)."
  exit 0
fi
echo "Uploaded build $VERSION ($BUILD). App Store Connect processes it for a few minutes."

echo "== Git"
git add Support/Info.plist Support/QuickLook-Info.plist CHANGELOG.md
git commit -m "Release $VERSION ($BUILD)" -m "Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>" || true
git tag -f "v$VERSION"
git push origin HEAD --tags
echo "Done. Next: App Store Connect ▸ Hashline ▸ $VERSION ▸ choose build $BUILD ▸ Add for Review."
