#!/usr/bin/env python3
"""Clear ICX-imposed disabledComponents on Android 14 shell.

`pm enable <pkg>/<Activity>` is rejected for shell (uid 2000) on Android 14, and
`pm uninstall --user 0` + `cmd package install-existing` preserves disabledComponents.
Pulling the APK splits, uninstalling, and reinstalling them clears the state cleanly.

Usage: python3 repair_app.py <BOX-IP> <package>
"""
import subprocess, sys, os

if len(sys.argv) != 3:
    sys.exit(f"Usage: {sys.argv[0]} <BOX-IP> <package>")

box, pkg = sys.argv[1], sys.argv[2]
adb = ["adb", "-s", f"{box}:5555"]
out = os.path.join("/tmp", "uiw4078atl-apk-backup", pkg)
os.makedirs(out, exist_ok=True)


def run(*args):
    r = subprocess.run(adb + list(args), capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit("FAILED: " + " ".join(args) + "\n" + (r.stdout + r.stderr).strip())
    return (r.stdout + r.stderr).strip()


paths = [l.split(":", 1)[1].strip()
         for l in run("shell", "pm", "path", pkg).splitlines()
         if l.startswith("package:")]
print(f"{pkg}: {len(paths)} APK(s)")
splits = []
for p in paths:
    dest = os.path.join(out, os.path.basename(p))
    run("pull", p, dest)
    splits.append(dest)

print("uninstall:", run("uninstall", pkg))
print("reinstall:", run("install-multiple", "-r", *splits))

dump = run("shell", "pm", "dump", pkg)
disabled = [l.strip() for l in dump.splitlines() if "disabledComponents:" in l]
print("disabledComponents entries remaining:", len(disabled))
