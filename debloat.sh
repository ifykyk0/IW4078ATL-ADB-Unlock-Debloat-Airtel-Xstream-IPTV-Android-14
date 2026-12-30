#!/usr/bin/env bash
# Run from your PC after ADB is connected. Usage: ./debloat.sh <BOX-IP>
set -euo pipefail
BOX="${1:-${BOX:-}}"
if [ -z "$BOX" ]; then
  echo "Usage: $0 <BOX-IP>   (or: BOX=192.168.x.x $0)" >&2
  exit 1
fi
ADB=(adb -s "$BOX:5555")

# Uninstall (user 0) the Airtel / Tata Elxsi enforcement and OTA updater layer.
# Reversible: adb -s <BOX>:5555 shell cmd package install-existing <package>
PACKAGES=(
  com.tataelxsi.icx
  com.airtel.tv
  com.airtel.fti
  com.apps.updater
  com.firmware.update
  com.droidlogic.updater
  com.vantiva.bootupcustomizer.settingsupdater
  com.technicolor.oba
  com.glance.tv.screensaver
  com.android.companiondevicemanager
  com.sdapp.emailsender
)

"${ADB[@]}" shell settings put global adb_enabled 1
"${ADB[@]}" shell settings put global development_settings_enabled 1
"${ADB[@]}" shell settings put global ota_disable_automatic_update 1

for p in "${PACKAGES[@]}"; do
  printf '%-55s ' "$p"
  "${ADB[@]}" shell pm uninstall --user 0 "$p" 2>&1
done

echo "--- keep these enabled so ADB comes back on boot ---"
for p in com.technicolor.enableServices com.technicolor.enableUpdates; do
  "${ADB[@]}" shell pm list packages | grep -x "package:$p"
done

echo "--- state ---"
"${ADB[@]}" shell 'for p in init.svc.adbd service.adb.tcp.port persist.sys.usb.config; do echo "$p=$(getprop $p)"; done'
