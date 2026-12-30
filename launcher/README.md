# CleanYourTV launcher (`com.gathin.tvhome`)

The Apple TV-style home screen used in this guide — clean, ad-free, remote-friendly,
with an app library, tile move/remove, custom dock, and a clock screensaver.

- **Upstream project:** <https://github.com/Gathin23/cleanyourtv> by **Gathin**
- **License:** MIT (Copyright (c) 2026 Gathin); the upstream LICENSE also notes the
  Outfit typeface has its own copyright.
- The APK here (`CleanYourTV-v3.2-com.gathin.tvhome.apk`, versionName `3.2`,
  versionCode `11`) is the same build distributed with the community
  "STB Comprehensive Guide" package, included for convenience. All rights belong to
  the original author; get the latest build/source from the upstream link.

> This launcher was originally documented for Jio STBs, but the APK itself runs fine
> on the Airtel/Vantiva UIW4078ATL (Android 14) once ADB is available.

## Install from a PC over ADB

```sh
adb connect <BOX-IP>:5555
adb -s <BOX-IP>:5555 install launcher/CleanYourTV-v3.2-com.gathin.tvhome.apk
adb -s <BOX-IP>:5555 shell cmd package set-home-activity com.gathin.tvhome/.MainActivity
```

Press **Home** on the remote — CleanYourTV should open. If the system asks which
launcher to use, pick **Home / CleanYourTV** and choose "Always".

## Recommended extras (optional)

Let the network pill show the real Wi-Fi/Ethernet name:

```sh
adb -s <BOX-IP>:5555 shell pm grant com.gathin.tvhome android.permission.ACCESS_FINE_LOCATION
adb -s <BOX-IP>:5555 shell pm grant com.gathin.tvhome android.permission.ACCESS_COARSE_LOCATION
```

Use its minimal clock as the screensaver (instead of the Airtel/Glance one):

```sh
adb -s <BOX-IP>:5555 shell settings put secure screensaver_components com.gathin.tvhome/.ClockDream
```

## Remote hotkey mapping

The launcher maps remote color/hotkeys through its own `InputKeyService` and
`config.xml` / theme config. On the Airtel remote, remap keys to the apps you
actually have (e.g. SmartTube instead of the stock YouTube TV app) from the
launcher's settings, or edit its config and re-import.

## Uninstall / go back

```sh
adb -s <BOX-IP>:5555 uninstall com.gathin.tvhome
# then set another launcher, e.g. Monet:
adb -s <BOX-IP>:5555 shell cmd package set-home-activity com.klevico.monet/.HomeActivity
```
