# Credits & sources

This guide is a write-up, testing log and automation of methods already published by
the Android TV / set-top-box modding community. The original researchers did the hard
reverse-engineering work; this repository only packages it for the
**Vantiva/Technicolor UIW4078ATL (Airtel Xstream IPTV, Android 14)** with copy-paste
scripts and screenshots from one working unit.

## Core ADB-enable research

- **[naviyanka/EnableGreyedADB](https://github.com/naviyanka/EnableGreyedADB)** —
  the central project documenting the greyed-out ADB toggle and the OEM broadcast
  method on Technicolor/Vantiva hardware, including the UIW4078ATL guide, device
  database and firmware analysis.
  - **[@ArchaicScorer](https://github.com/ArchaicScorer)** — exported intents,
    components and content-provider inventory for the UIW4078ATL firmware
    (`com.technicolor.enableServices`, `com.technicolor.enableUpdates`,
    `content://com.technicolor.contentprovider/...`), and the confirmed broadcast
    result on build `14.48.048-261126`.
  - **[@rickjoeantony](https://github.com/rickjoeantony)** — confirmed the ordered
    service-warm-up sequence on the older `14.46.046-251113` build, explained the
    cold `EnableService$1` receiver guard, and published the reproducer gist.
  - **[@Arnav-Sood03](https://github.com/Arnav-Sood03)** — the detailed
    Termux `11.sh`–`15.sh` test logs that isolated the
    `Failed transaction (2147483646)` / Android-14 `cmd` uid-gate and the
    app-context content-provider alternative.
  - **[@bharathraj0643](https://github.com/bharathraj0643)** — the screenshot/share
    and TV Quick Actions routes for opening Termux when its launcher icon is blocked.
  - **[@krishnakushwa455-crypto](https://github.com/krishnakushwa455-crypto)** —
    the end-to-end suspended-box, phone-only walkthrough and post-debloat findings.
  - **[@TechMorgan](https://github.com/TechMorgan)** — full OTA firmware analysis
    (partitions, packages, init scripts, enforcement layer).
  - **[@naviyanka](https://github.com/naviyanka)** — project maintainer, methodology
    docs and issue triage.

## Independent discovery

- **[cheekupie-sh/xtreme-sidedoor](https://github.com/cheekupie-sh/xtreme-sidedoor)** —
  independently discovered the same Technicolor/Vantiva OEM developer trigger
  (December 2026) for the UIW4078ATL / ASD-6101SR.

## Launcher

- **[Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv)** by
  **[Gathin](https://github.com/Gathin23)** — the CleanYourTV Apple-TV-style
  Android TV launcher (`com.gathin.tvhome`, MIT License) bundled in
  [`launcher/`](launcher/). The launcher's own LICENSE applies to that APK and its
  font assets.
- **STB Comprehensive Guide** (Romy and contributors, MIT) — the community STB
  deployment guide whose packaged CleanYourTV build/config and deploy scripts were
  used as reference and as the source of the bundled APK.

## Community testing & discussion

- The **r/Airtel** and **r/AndroidTV** communities and the
  **XDA Forums** Airtel Xstream / operator-box threads, where users compared
  firmware builds, launch routes and debloat results.

## Tools used

- [Android Platform Tools / ADB](https://developer.android.com/tools/releases/platform-tools)
- [Termux](https://termux.dev/) and its `am`/`cmd` shims
- [scrcpy](https://github.com/Genymobile/scrcpy)
- [Projectivy Launcher](https://play.google.com/store/apps/details?id=com.spocky.projengmenu),
  [Monet Launcher](https://play.google.com/store/apps/details?id=com.klevico.monet),
  [SmartTube](https://github.com/yuliskov/SmartTube),
  [VLC for Android](https://www.videolan.org/vlc/download-android.html),
  [Shizuku](https://shizuku.rikka.app/)

If any attribution is missing or incorrect, please open an issue or pull request.
