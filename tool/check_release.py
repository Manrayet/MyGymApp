#!/usr/bin/env python3
"""Checks the Android release configuration. Run from the project root.

    python tool/check_release.py          # report only
    python tool/check_release.py --fix    # also set the app name
"""
import re
import sys
from pathlib import Path

NAME = "MyGymApp"
MAIN = Path("android/app/src/main")
failed = False


def report(ok, text, warn=False):
    global failed
    print(f"  {'OK  ' if ok else 'WARN' if warn else 'FAIL'}  {text}")
    if not ok and not warn:
        failed = True


def read(path):
    return Path(path).read_text(encoding="utf-8") if Path(path).exists() else ""


def write(path, text):
    Path(path).write_text(text, encoding="utf-8", newline="")


def fix_name():
    manifest = MAIN / "AndroidManifest.xml"
    raw = manifest.read_bytes().decode("utf-8")
    new = re.sub(r'(<application\b[^>]*?android:label=")[^"]*(")',
                 rf"\g<1>{NAME}\g<2>", raw, count=1, flags=re.S)
    if new != raw:
        write(manifest, new)
    for strings in MAIN.glob("res/values*/strings.xml"):
        raw = strings.read_bytes().decode("utf-8")
        new = re.sub(r'(<string name="app_name"[^>]*>)[^<]*(</string>)',
                     rf"\g<1>{NAME}\g<2>", raw)
        if new != raw:
            write(strings, new)


def main():
    manifest_path = MAIN / "AndroidManifest.xml"
    if not manifest_path.exists():
        sys.exit("Run this from the project root (AndroidManifest.xml not found).")
    if "--fix" in sys.argv:
        fix_name()

    manifest = read(manifest_path)
    gradle = read("android/app/build.gradle.kts") or read("android/app/build.gradle")

    label = re.search(r'<application\b[^>]*?android:label="([^"]*)"', manifest, re.S)
    report(bool(label) and label.group(1) in (NAME, "@string/app_name"),
           f"app label: {label.group(1) if label else 'missing'}")
    for strings in MAIN.glob("res/values*/strings.xml"):
        found = re.search(r'name="app_name"[^>]*>([^<]*)<', read(strings))
        if found:
            report(found.group(1) == NAME, f"{strings.parent.name}: app_name={found.group(1)}")

    app_id = re.search(r'applicationId\s*=?\s*["\']([^"\']+)', gradle)
    report(bool(app_id) and not app_id.group(1).startswith("com.example"),
           f"applicationId: {app_id.group(1) if app_id else 'missing'}")

    report('android:icon="@mipmap/ic_launcher"' in manifest, "manifest icon")
    report((MAIN / "res/mipmap-anydpi-v26/ic_launcher.xml").exists(),
           "adaptive icon generated (dart run flutter_launcher_icons)")

    for name in ("POST_NOTIFICATIONS", "VIBRATE", "USE_EXACT_ALARM", "SCHEDULE_EXACT_ALARM"):
        report(f"android.permission.{name}" in manifest, f"permission {name}")
    report("android.permission.INTERNET" not in manifest,
           "no INTERNET permission in the release manifest", warn=True)

    report("mygymapp.timer.TimerReceiver" in manifest, "timer receiver declared")
    report("com.dexterous" not in manifest, "old notification plugin removed")
    sources = "".join(read(p) for p in MAIN.rglob("MainActivity.kt"))
    report("TimerBridge.attach" in sources, "MainActivity attaches TimerBridge")

    version = re.search(r"^version:\s*([\d.]+)\+(\d+)", read("pubspec.yaml"), re.M)
    constants = read("lib/core/constants/app_constants.dart")
    shown = re.search(r"version\s*=\s*'([^']+)'", constants)
    report(bool(version), f"pubspec version: {'+'.join(version.groups()) if version else 'missing'}")
    report(bool(version and shown) and version.group(1) == shown.group(1),
           "version shown in the app matches pubspec")
    report("YOUR_USER" not in constants, "repositoryUrl filled in", warn=True)

    report(Path("android/key.properties").exists() and "signingConfigs" in gradle,
           "own release signing key (otherwise the debug key is used)", warn=True)

    print("\nSomething needs fixing." if failed else "\nReady to build.")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
