# Technical findings (UIW4078ATL, build 14.46.046-251113)

## 1. Why `am` fails with `Failed transaction (2147483646)`

`2147483646` = `0x80000002` (`FAILED_TRANSACTION`), thrown at the Binder layer by
`system_server`'s ActivityManager shell-command transaction before any command runs.

On Android 14, the native `/system/bin/cmd` shell-command interface is restricted to
`shell` (uid 2000) / `root` (uid 0). `/system/bin/am` is a shell wrapper that calls
`cmd activity "$@"`, so calling `/system/bin/am` from Termux (`u0_a*`) fails too.

**Termux's `$PREFIX/bin/am` and `$PREFIX/bin/cmd` are shims** that dispatch via
`app_process` in the app's own process and therefore work from `u0_a*`.

Observed failures (all caused by breaking the shim resolution):

| Mistake | Symptom |
|---|---|
| `export PATH=/system/bin:/vendor/bin:$PATH` | `cmd: Failure calling service activity: Failed transaction (2147483646)` |
| `unset LD_PRELOAD` while `PATH` still has Termux first | `/system/bin/am[9]: .../usr/bin/cmd: Permission denied` (RC=126) |
| Prefixing `/system/bin/am` explicitly | Same `FAILED_TRANSACTION` |

Fix: leave `PATH`, `LD_PRELOAD`, and `LD_LIBRARY_PATH` untouched and call plain `am`.

## 2. Why the ordered sequence is needed on 14.46

On `14.46.046-251113`, a cold `oem.intent.action.DEVELOPER_ENABLE` broadcast does not
transition `init.svc.adbd`. Warming `com.technicolor.enableServices/.EnableService` and
opening `com.android.tv.settings/.system.development.DevelopmentActivity` first (which
reads `content://com.technicolor.contentprovider/info/adb` and syncs `adb_enabled`) makes
the broadcast take effect. Newer `14.48.048-261126` reportedly needs only the broadcast.

## 3. Persistence

- `adb_enabled=1` (Settings.Global), `development_settings_enabled=1`
- `persist.sys.usb.config=adb`
- `service.adb.tcp.port=5555` restored at boot by `com.technicolor.enableServices`
- `/info/adb` provider row `value=1`, backed by `/mnt/vendor/rsv/info.enable`
- `setprop persist.adb.tcp.port 5555` is denied by SELinux even for uid 2000, but is unnecessary.

Verified across multiple full reboots with DNS blocking removed and all Airtel apps uninstalled.

## 4. `disabledComponents` restriction

`com.tataelxsi.icx` held `CHANGE_COMPONENT_ENABLED_STATE` and disabled launcher activities
on Termux, Monet, Projectivy, YouTube TV/Music, Netflix, Apple TV, etc.

- `pm enable` from `adb shell`: `java.lang.SecurityException: Shell cannot change component state` (Android 14 explicitly bars shell/root from this API).
- `pm uninstall --user 0` + `cmd package install-existing`: preserves `disabledComponents`.
- `pm install -r` of the same APK: preserves `disabledComponents`.
- **Working fix for third-party apps:** pull APK splits → `adb uninstall <pkg>` → `adb install-multiple -r <splits>`.
- **System `/product/app` YouTube TV / Music:** `pm uninstall --user 0` + reinstall preserves the disabled activity, so install the standard `com.google.android.youtube` APK instead and disable the broken system packages.

## 5. Root feasibility

Locked bootloader (`ro.boot.flash.locked=1`, `verifiedbootstate=green`,
`vbmeta.device_state=locked`), `ro.debuggable=0`, `user`/`release-keys`,
signed A/B erofs partitions, Android 14 security patch 2025-09-01, no public root
exploit, no unlocked bootloader or custom ROM for Amlogic S905Y5. Software root is
therefore not available; `uid=2000(shell)` ADB covers all practical needs here.
