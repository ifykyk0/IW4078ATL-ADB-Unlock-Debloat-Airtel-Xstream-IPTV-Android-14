#!/usr/bin/env bash
# Re-enable "Install unknown apps" on the UIW4078ATL.
#
# On this Airtel ROM the Settings -> Security -> "Install unknown apps" screen is
# removed/hard-patched (SecurityFragment.needToShowManageResource() returns false),
# but the per-app AppOps permission that backs it can still be granted over ADB.
# `adb install` from a PC bypasses this entirely; this script is for on-device
# file managers / APK installers.
#
# Usage: ./enable_unknown_sources.sh [BOX-IP]
set -euo pipefail
BOX="${1:-${BOX:-}}"
if [ -z "$BOX" ]; then
  echo "Usage: $0 <BOX-IP>   (or: BOX=192.168.x.x $0)" >&2
  exit 1
fi
SERIAL="$BOX:5555"
ADB=(adb -s "$SERIAL")

adb connect "$SERIAL" >/dev/null

echo "== device policy (want: no Device Owner / no DISALLOW_INSTALL) =="
"${ADB[@]}" shell dumpsys device_policy \
  | grep -iE "Device Owner Type|DISALLOW_INSTALL" || echo "  (none)"

# Legacy global switch (harmless/no-op on modern Android, kept for completeness).
"${ADB[@]}" shell settings put global install_non_market_apps 1 || true

# Common file managers / APK installers / browsers - granted only if installed.
CURATED=(
  com.cxinventor.file.explorer          # CX File Explorer
  app.pwhs.universalinstaller           # Universal APK Installer
  com.android.chrome
  com.android.chrome.beta
  com.brave.browser
  org.mozilla.firefox
  org.mozilla.fenix
  com.microsoft.emmx
  com.duckduckgo.mobile.android
  com.opera.browser
  com.opera.mini.native
  com.vivaldi.browser
  com.kiwibrowser.browser
  com.tvbro.browser
  com.ghostery.android.ghostery
)

grant() {
  local p="$1"
  if "${ADB[@]}" shell cmd appops set "$p" REQUEST_INSTALL_PACKAGES allow 2>/dev/null; then
    echo "  allowed: $p"
  fi
}

echo "== curated apps present on the box =="
for p in "${CURATED[@]}"; do
  if "${ADB[@]}" shell pm list packages "$p" | grep -q "package:$p"; then
    grant "$p"
  fi
done

echo "== any third-party app that declares REQUEST_INSTALL_PACKAGES =="
while IFS= read -r p; do
  [ -z "$p" ] && continue
  if "${ADB[@]}" shell dumpsys package "$p" \
       | grep -q "android.permission.REQUEST_INSTALL_PACKAGES"; then
    grant "$p"
  fi
done < <("${ADB[@]}" shell pm list packages -3 | sed 's/^package://' | tr -d '\r')

echo "== resulting allow-list =="
while IFS= read -r p; do
  [ -z "$p" ] && continue
  op=$("${ADB[@]}" shell cmd appops get "$p" REQUEST_INSTALL_PACKAGES 2>/dev/null | head -n1 || true)
  case "$op" in
    *allow*) echo "  $p -> $op" ;;
  esac
done < <("${ADB[@]}" shell pm list packages -3 | sed 's/^package://' | tr -d '\r')

cat <<'TIP'

Done. Open the file manager / installer on the TV and tap an APK.
From a PC, `adb -s <BOX-IP>:5555 install app.apk` always works without this.
TIP
