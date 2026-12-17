#!/bin/zsh
# Checks that an app is the expected variant (ADR 0022): the App Store build must carry no trace of
# the updater, the website build must carry all of it. Both release scripts run this.
# Usage: scripts/check-variant.sh appstore|web <Hashline.app>
set -euo pipefail
VARIANT=${1:?appstore or web}
APP=${2:?path to Hashline.app}
[[ -d "$APP" ]] || { echo "No app at $APP" >&2; exit 2; }

found=()
missing=()
check() {  # check <name> <command…>
  local name=$1; shift
  if "$@" >/dev/null 2>&1; then found+=("$name"); else missing+=("$name"); fi
}
links_sparkle() { otool -L "$APP/Contents/MacOS/Hashline" | grep -q Sparkle; }
has_keys() { plutil -convert xml1 -o - "$APP/Contents/Info.plist" | grep -q "<key>SU"; }
has_entitlement() { codesign -d --entitlements - --xml "$APP" | grep -q -e "-spk[si]<"; }

check "Sparkle.framework" test -d "$APP/Contents/Frameworks/Sparkle.framework"
check "linked Sparkle" links_sparkle
check "SU* keys" has_keys
check "mach-lookup entitlement" has_entitlement

case "$VARIANT" in
  appstore) [[ ${#found} == 0 ]] || { echo "The App Store build contains: ${(j:, :)found}" >&2; exit 1; } ;;
  web) [[ ${#missing} == 0 ]] || { echo "The website build lacks: ${(j:, :)missing}" >&2; exit 1; } ;;
  *) echo "Unknown variant $VARIANT" >&2; exit 2 ;;
esac
echo "Variant $VARIANT: OK"
