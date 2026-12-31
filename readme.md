# UIW4078ATL ADB Unlock & Debloat (Airtel Xstream IPTV, Android 14)

A practical, reproducible guide to enable **persistent ADB** on a suspended/locked
**Vantiva / Technicolor UIW4078ATL** (`XstreamIPTV1-VT`, Amlogic S905Y5, Android 14),
remove the Airtel/Tata Elxsi management layer, and use a normal launcher + YouTube.

> **Scope / ethics:** For educational and personal use on hardware you own or are
> authorised to modify. This does **not** restore Airtel subscriptions, paid channels,
> or bypass any paywall — it only unlocks on-device Android settings so you can install
> and run ordinary apps on an otherwise unusable box.

---

## Tested configuration

| Field | Value |
|---|---|
| Model | Vantiva / Technicolor `UIW4078ATL` (`XstreamIPTV1-VT`) |
| SoC | Amlogic S905Y5 (32-bit userspace, `armeabi-v7a`) |
| Android | 14 (SDK 34), `user` / `release-keys` |
| Build | `14.46.046-251113` (fingerprint `Airtel-Xstream/XstreamIPTV1_VT/UIW4078ATL:14/UKG3.241009.001/14.46.046-251113:user/release-keys`) |
| Security patch | 2025-09-01 |
| State | Suspended subscription; Play Store/USB debugging blocked by `com.tataelxsi.icx` |

**Credits:** The OEM broadcast method, firmware analysis and most of the hard
reverse-engineering were published by the community in
[naviyanka/EnableGreyedADB](https://github.com/naviyanka/EnableGreyedADB) (with
[@ArchaicScorer](https://github.com/ArchaicScorer),
[@rickjoeantony](https://github.com/rickjoeantony),
[@Arnav-Sood03](https://github.com/Arnav-Sood03),
[@bharathraj0643](https://github.com/bharathraj0643) and others) and independently by
[cheekupie-sh/xtreme-sidedoor](https://github.com/cheekupie-sh/xtreme-sidedoor).
The launcher is [CleanYourTV by Gathin](https://github.com/Gathin23/cleanyourtv).
This repo by **[Sanchit Sood](https://github.com/Soodsanchit1)** adds the tested
Termux sequence for this exact unit, the **critical PATH pitfall** behind
`Failed transaction (2147483646)`, the **post-ADB cleanup + launcher repair**
scripts, and the screenshots. See **[CREDITS.md](CREDITS.md)** for the full list.

---

## Screenshots

| The **Allow USB debugging?** prompt to accept after the broadcast | **CleanYourTV** launcher (`com.gathin.tvhome`) after debloat |
|---|---|
| ![Allow USB debugging prompt on the TV](USB.jpeg) | ![CleanYourTV home screen with YouTube, JioHotstar and other apps](screenshots/home-launcher.jpg) |

| SmartTube — ad-free YouTube TV client (remote-friendly) | Termux ready for the enable commands |
|---|---|
| ![SmartTube browse screen on the box](screenshots/smarttube.jpg) | ![Termux prompt on the box](screenshots/termux.jpg) |

---

## The one thing that makes it work (read this first)

On this Android 14 build, `am`/`pm`/`cmd` from an **untrusted app** (Termux, `u0_a*`)
must go through **Termux's own shims** in `$PREFIX/bin` (`/data/data/com.termux/files/usr/bin/am`
and `.../cmd`). Those shims invoke `app_process` in app context.

**Do NOT run `export PATH=/system/bin:/vendor/bin:$PATH` or `unset LD_PRELOAD` before `am`.**
That forces the raw `/system/bin/cmd`, whose `cmd activity` shell-command transaction is
uid-gated on Android 14 and fails with:

```
cmd: Failure calling service activity: Failed transaction (2147483646)
```

`/system/bin/am` itself is a wrapper that calls `cmd activity`, so prefixing `/system/bin/am`
has the same problem. Check before running anything:

```sh
command -v am    # want: /data/data/com.termux/files/usr/bin/am
command -v cmd   # want: /data/data/com.termux/files/usr/bin/cmd
```

---

## Step 1 — Open Termux on the locked box

1. If you have a working Play Store (Settings → Apps → See all apps → Google Play Store → Open),
   install **Termux** (Play Store build) and optionally **Monet Launcher** (`com.klevico.monet`)
   or **Projectivy Launcher** (`com.spocky.projengmenu`).
2. On a suspended box the launcher disables newly installed apps' "Open" button. Known ways
   to bring Termux to the foreground anyway:
   - **Share sheet:** Play Store → app page → Share → choose **Termux** as target.
   - **Projectivy route:** Settings → Accessibility → enable **Projectivy Launcher** → tap its
     gear icon → Configuration → Projectivy Settings → **Export backup** → pick **Termux** →
     **Edit Directory** → type `cd` and Enter.
   - **TV Quick Actions** shortcut, or Google TV phone app as a keyboard for pasting.
3. Turn **Developer options** ON first (Settings → About → tap **Build** 7 times). The
   **USB debugging** toggle may stay greyed out — that's expected; the broadcast bypasses it.

---

## Step 2 — Enable ADB from Termux

### Find the box's IP address first

The IP is **not the same for everyone** — your router assigns it, and home networks
use different subnets (`192.168.0.x`, `192.168.1.x`, `192.168.2.x`, …). Find yours on the TV:

- **Settings → Network & Internet →** select the connected network → **IP address**, or
- **Settings → Device Preferences → About → Status → IP address**, or
- your router's DHCP lease list: look for hostname **`XstreamIPTV1-VT`**.

It will look like `192.168.2.119` (that was this box on the author's network — yours will differ).
Use that address wherever **`<BOX-IP>`** appears below. `<PC-IP>` is your computer's LAN IP
(`hostname -I` on Linux, `ipconfig` on Windows, `ifconfig`/Settings on macOS).

Serve `enable_adb_termux.sh` from your PC on the same LAN (or type the commands
directly). Example, from the folder you cloned:

```sh
# PC (replace with your own LAN IP):
HOST_IP=$(hostname -I | awk '{print $1}')
python3 -m http.server 8000 --bind "$HOST_IP"
```

In Termux on the box:

```sh
curl <PC-IP>:8000/enable_adb_termux.sh | sh
```

Or run the core sequence directly (default Termux PATH — **no `export PATH`**):

```sh
PKG=com.technicolor.enableServices
SVC="$PKG/.EnableService"
DEV=com.android.tv.settings/.system.development.DevelopmentActivity

am start-foreground-service -n "$SVC"
am startservice -n "$SVC"
am start -a android.settings.APPLICATION_DEVELOPMENT_SETTINGS -n "$DEV"
sleep 3
am broadcast -W -a oem.intent.action.DEVELOPER_ENABLE -p "$PKG" --ez toggle_value true
am startservice -n "$SVC"
sleep 2
getprop init.svc.adbd          # -> running
getprop service.adb.tcp.port   # -> 5555
```

On newer build `14.48.048-261126`, the bare broadcast alone is reported sufficient:

```sh
am broadcast -W -a oem.intent.action.DEVELOPER_ENABLE -p com.technicolor.enableServices --ez toggle_value true
```

Accept the **"Allow USB debugging?"** popup on the TV, then from your PC:

```sh
adb connect <BOX-IP>:5555
adb -s <BOX-IP>:5555 shell id   # -> uid=2000(shell)
```

---

## Step 3 — Remove the Airtel / Tata Elxsi lock and keep ADB permanent

Run `debloat.sh` from your PC, passing your box's IP (or set `BOX=...` in the environment):

```sh
./debloat.sh <BOX-IP>          # e.g. ./debloat.sh 192.168.2.119
```

This uninstalls the enforcement/OTA apps for user 0, sets `adb_enabled=1`,
`development_settings_enabled=1`, and `ota_disable_automatic_update=1`.
It **keeps** `com.technicolor.enableServices` and `com.technicolor.enableUpdates`,
which re-arm ADB on every boot. Verified persistent across multiple full reboots:

```
init.svc.adbd=running
service.adb.tcp.port=5555
persist.sys.usb.config=adb
adb_enabled=1
```

Everything is reversible: `adb shell cmd package install-existing <package>`.

---

## Step 4 — Repair disabled launcher activities & set your launcher

`com.tataelxsi.icx` had `CHANGE_COMPONENT_ENABLED_STATE` and disabled the main activity of
Termux, Monet/Projectivy, YouTube TV, Netflix, etc. Android 14 refuses `pm enable` from
`shell` (`SecurityException: Shell cannot change component state`), and
`pm uninstall --user 0` + `install-existing` preserves `disabledComponents`.

**What works:** pull the APK splits, fully uninstall, then reinstall them once ICX is gone.
See [`repair_app.py`](repair_app.py) (automates this for any package), e.g.:

```sh
python3 repair_app.py <BOX-IP> com.klevico.monet
python3 repair_app.py <BOX-IP> com.termux
python3 repair_app.py <BOX-IP> com.spocky.projengmenu
```

Then set the default home launcher:

```sh
adb -s <BOX-IP>:5555 shell cmd package set-home-activity com.klevico.monet/com.klevico.monet.HomeActivity
# or Projectivy:
adb -s <BOX-IP>:5555 shell cmd package set-home-activity com.spocky.projengmenu/com.spocky.projengmenu.ui.home.MainActivity
```

### Recommended launcher: CleanYourTV (Apple TV-style)

The launcher shown in the screenshots is **CleanYourTV** (`com.gathin.tvhome`, aka
"Home"/Gathin TV Home) by [Gathin](https://github.com/Gathin23/cleanyourtv) (MIT).
A copy of the APK is included in this repo under [`launcher/`](launcher/):

```sh
adb -s <BOX-IP>:5555 install launcher/CleanYourTV-v3.2-com.gathin.tvhome.apk
adb -s <BOX-IP>:5555 shell cmd package set-home-activity com.gathin.tvhome/.MainActivity
# optional: let the network pill show the real SSID / interface name
adb -s <BOX-IP>:5555 shell pm grant com.gathin.tvhome android.permission.ACCESS_FINE_LOCATION
adb -s <BOX-IP>:5555 shell pm grant com.gathin.tvhome android.permission.ACCESS_COARSE_LOCATION
```

More details, the clock screensaver, remote-key mapping and uninstall steps are in
[`launcher/README.md`](launcher/README.md). Monet and Projectivy remain good alternatives.

The built-in `com.google.android.youtube.tv` and `com.google.android.youtube.tvmusic`
activities are also disabled by ICX and cannot be re-enabled without root; simply install
the standard **YouTube** APK (`com.google.android.youtube`, universal/armeabi-v7a) via
`adb install` and disable the broken system ones:

```sh
adb -s <BOX-IP>:5555 install youtube.apk
adb -s <BOX-IP>:5555 shell pm disable-user --user 0 com.google.android.youtube.tv
adb -s <BOX-IP>:5555 shell pm disable-user --user 0 com.google.android.youtube.tvmusic
```

---

## Step 5 — Install unknown apps (the Settings option is missing)

The ROM removes the **Settings → Security → Install unknown apps** screen
(`SecurityFragment.needToShowManageResource()` / `isUnknownSourcesBlocked()` are
hard-patched), but the per-app AppOps permission behind that screen can still be
granted over ADB. Run the helper from your PC:

```sh
./enable_unknown_sources.sh <BOX-IP>
```

It grants `REQUEST_INSTALL_PACKAGES` to CX File Explorer, Universal Installer,
common browsers, and any installed third-party app that requests the permission.

Or do it manually for a specific file manager / installer:

```sh
adb -s <BOX-IP>:5555 shell cmd appops set com.cxinventor.file.explorer REQUEST_INSTALL_PACKAGES allow
adb -s <BOX-IP>:5555 shell cmd appops set app.pwhs.universalinstaller REQUEST_INSTALL_PACKAGES allow
```

Then open the file manager on the TV and tap an APK. Installing from a PC with
`adb install app.apk` never needed this permission in the first place.

---

## Root status

Not achievable via software on this build: `ro.boot.flash.locked=1`,
`ro.boot.verifiedbootstate=green`, `ro.boot.vbmeta.device_state=locked`,
`ro.debuggable=0`, `user`/`release-keys`, signed A/B erofs partitions, no public root
exploit for Android 14 patch 2025-09-01, and no custom ROM for S905Y5.
Hardware UART / Amlogic burn-mode unlocking requires opening the box and risks bricking it.

`adb shell` (`uid=2000(shell)`) already provides app install/uninstall, settings changes,
shared-storage access, and shell commands — enough for everything in this guide. If an app
needs elevated Android API access, Shizuku can be started from `adb shell`.

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Failed transaction (2147483646)` | You overrode `PATH` or used `/system/bin/am`. Use default Termux PATH so `am` resolves to `/data/data/com.termux/files/usr/bin/am`. |
| `RC=126` `/system/bin/am[9]: .../usr/bin/cmd: Permission denied` | `LD_PRELOAD` was unset while `PATH` still pointed to Termux's `cmd`. Don't touch either variable. |
| `getprop init.svc.adbd` = `stopped`, `service.adb.tcp.port` = `5555` | Broadcast/service sequence didn't dispatch; check `command -v am` and redo Step 2. |
| "Open" button disabled on installed apps | ICX disabled their launcher activity; run Step 4 repair. |
| Developer options on but USB debugging greyed out | Normal on suspended boxes; `adbd` still comes up via the broadcast. |
| `adb connect` says `connection refused` | Accept the on-TV "Allow USB debugging?" prompt; check `adb shell settings get global adb_enabled`. |
| No "Install unknown apps" option in Settings | The ROM removed that screen; run `./enable_unknown_sources.sh <BOX-IP>` or grant the AppOps permission manually (Step 5). |
| Installing an APK from a file manager is blocked | Grant `REQUEST_INSTALL_PACKAGES` to that file manager/installer (Step 5), or just use `adb install`. |

---

## Files

- `enable_adb_termux.sh` — run inside Termux on the box (the ordered ADB-enable sequence).
- `debloat.sh` — run from PC via ADB; removes Airtel/ICX/updaters and locks in ADB.
- `repair_app.py` — pull splits → uninstall → reinstall to clear ICX's `disabledComponents`.
- `enable_unknown_sources.sh` — grants the hidden "install unknown apps" AppOps permission to file managers/installers.
- `findings.md` — technical notes on the Binder/PATH pitfall, component-state restriction, and root.
- `CREDITS.md` — full attribution to the researchers and projects this guide builds on.
- `launcher/` — the recommended **CleanYourTV** launcher APK (`com.gathin.tvhome`) plus install/configuration notes.
- `USB.jpeg`, `screenshots/` — photos and ADB screenshots of the working box.
- `LICENSE` — MIT (guide); the bundled launcher is MIT-licensed by Gathin, see `launcher/README.md`.

---

## Credits

This work builds on published community research — full attribution to the
researchers, launcher author and tooling projects is in **[CREDITS.md](CREDITS.md)**.
In particular: [naviyanka/EnableGreyedADB](https://github.com/naviyanka/EnableGreyedADB),
[cheekupie-sh/xtreme-sidedoor](https://github.com/cheekupie-sh/xtreme-sidedoor), and
[Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv).

## Author

**Main contributor:** **Sanchit Sood** — testing, packaging, scripts and docs for this unit.

- Discord: **boss baby** (`bossbaby0107`)
- GitHub: [@Soodsanchit1](https://github.com/Soodsanchit1)

> Security research / educational use only, on hardware you own or are authorised to test.
> The CPE is the operator's property; do not use this to obtain or resell paid service.