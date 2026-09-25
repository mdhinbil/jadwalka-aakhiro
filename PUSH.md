# Getting Jadwalka Aakhiro onto GitHub and building the APK

The repo holds only `lib/`, `test/`, `tools/`, `pubspec.yaml`, `assets/` and the
workflow. The `android/` and `web/` folders are generated in CI, so there is
nothing platform-specific to keep in git — the same arrangement as Shaqo Kaab.

## Once, to create the repo

1. Make an empty repo on GitHub called **jadwalka-aakhiro** (no README, no
   .gitignore — this folder already has both).
2. In this folder:

```
git init
git add .
git commit -m "Jadwalka Aakhiro - daily schedule of worship, offline"
git branch -M main
git remote add origin https://github.com/mdhinbil/jadwalka-aakhiro.git
git push -u origin main
```

If it asks for a password, GitHub wants a **personal access token**, not your
account password: github.com → Settings → Developer settings → Personal access
tokens → Tokens (classic) → Generate, tick **repo**. Paste the token as the
password.

## Every time after that

```
git add .
git commit -m "what changed"
git push
```

The push starts the build. Watch it under the **Actions** tab. When it finishes
there is one release with two files attached:

| File | For |
|------|-----|
| `JadwalkaAakhiro-<n>.apk` | an Android phone or tablet |
| `JadwalkaAakhiro-web-<n>.zip` | a web server — unzip into any folder on the site |

The web ZIP is built with a relative base href, so it works whether you drop it
at the root or in a folder like `mareegtech.com/jadwal/`.

## Installing the APK on a phone

It is not on Google Play, so the phone will want permission once:

1. Copy the `.apk` to the phone, or open the release page on the phone itself.
2. Tap it. Android asks about installing from this source — allow it.
3. It installs as **Jadwalka Aakhiro**. Nothing to sign in to; it opens on today.

## If the build fails

Read the failing step in Actions. The ones that matter:

- **Analyze** — a real code problem.
- **Somali phrases still line up** — a phrase was reworded in a screen and its
  entry in `lib/data/so.dart` is now dead, or a new `t('...')` was never
  translated. The step prints exactly which. Neither is a compile error, so
  nothing else catches it.
- **The APK asks for nothing it does not need** — something pulled in a package
  that wants the internet. This app has no server; if a dependency now needs
  the network, that is the thing to question, not the check.
- **Build APK** — usually an Android toolchain change rather than our code.

## Checking before you push

```
python tools/check_phrases.py
```

`flutter analyze` and `flutter test` need Flutter, which is not installed on
this machine — CI runs both. If you do install it, run them here first; it
takes seconds instead of minutes.
