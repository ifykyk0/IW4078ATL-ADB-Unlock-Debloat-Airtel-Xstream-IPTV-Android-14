#!/data/data/com.termux/files/usr/bin/sh
# Run inside Play-Store Termux on Vantiva UIW4078ATL (build 14.46.046-251113).
# CRITICAL: do NOT override PATH or unset LD_PRELOAD - Termux's own am/cmd shims
# in $PREFIX/bin are required; raw /system/bin/cmd is uid-gated on Android 14.
PKG=com.technicolor.enableServices
SVC="$PKG/.EnableService"
DEV=com.android.tv.settings/.system.development.DevelopmentActivity
LOG=/sdcard/Download/adb_unlock.log

echo "am=$(command -v am)  cmd=$(command -v cmd)" | tee "$LOG"
echo "build=$(getprop ro.build.version.incremental)" | tee -a "$LOG"

am start-foreground-service -n "$SVC" 2>&1 | tee -a "$LOG"
am startservice -n "$SVC" 2>&1 | tee -a "$LOG"
am start -a android.settings.APPLICATION_DEVELOPMENT_SETTINGS -n "$DEV" 2>&1 | tee -a "$LOG"
sleep 3
am broadcast -W -a oem.intent.action.DEVELOPER_ENABLE -p "$PKG" --ez toggle_value true 2>&1 | tee -a "$LOG"
am startservice -n "$SVC" 2>&1 | tee -a "$LOG"
sleep 2

echo "--- result ---" | tee -a "$LOG"
echo "init.svc.adbd=$(getprop init.svc.adbd)" | tee -a "$LOG"
echo "service.adb.tcp.port=$(getprop service.adb.tcp.port)" | tee -a "$LOG"
echo "Accept the 'Allow USB debugging?' popup on the TV, then: adb connect <BOX-IP>:5555"
