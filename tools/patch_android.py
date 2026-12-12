"""Jadwalka Aakhiro - patch the Android project that `flutter create` made in CI.

* Moves the home-screen entry off MainActivity onto three activity-aliases,
  one per language, so the app's name on the phone follows its language.
* Names the app properly (flutter create calls it "jadwalka_aakhiro").
* Drops in our MainActivity.kt, which switches the alias.

Run from the project root after `flutter create`:  python3 tools/patch_android.py
"""

import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"
KOTLIN_DIR = ROOT / "android/app/src/main/kotlin/com/mareegtech/jadwalka_aakhiro"

NAMES = [  # alias, label, enabled on a fresh install (the app opens in Somali)
    ("LauncherSo", "Jadwalka Aakhiro", "true"),
    ("LauncherEn", "Akhirah Schedule", "false"),
    ("LauncherAr", "جدول الآخرة", "false"),
]


def main():
    xml = MANIFEST.read_text(encoding="utf-8")

    xml, n = re.subn(r'android:label="[^"]*"', 'android:label="Jadwalka Aakhiro"', xml, count=1)
    if n != 1:
        sys.exit("STOP: no android:label on <application>")

    # The MAIN/LAUNCHER intent-filter inside MainActivity.
    launcher = re.compile(
        r"\s*<intent-filter>\s*<action android:name=\"android.intent.action.MAIN\"\s*/>\s*"
        r"<category android:name=\"android.intent.category.LAUNCHER\"\s*/>\s*</intent-filter>",
        re.S)
    xml, n = launcher.subn("", xml, count=1)
    if n != 1:
        sys.exit("STOP: could not find MainActivity's launcher intent-filter")

    aliases = "".join(f"""
        <activity-alias
            android:name=".{alias}"
            android:label="{label}"
            android:enabled="{enabled}"
            android:exported="true"
            android:targetActivity=".MainActivity">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity-alias>""" for alias, label, enabled in NAMES)
    xml = xml.replace("</activity>", "</activity>" + aliases, 1)
    MANIFEST.write_text(xml, encoding="utf-8")

    KOTLIN_DIR.mkdir(parents=True, exist_ok=True)
    for old in KOTLIN_DIR.glob("MainActivity.*"):
        old.unlink()
    shutil.copy(ROOT / "platform/android/MainActivity.kt", KOTLIN_DIR / "MainActivity.kt")
    print("Android patched: 3 launcher names (so/en/ar), MainActivity.kt in place")


if __name__ == "__main__":
    main()
