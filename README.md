# Jadwalka Aakhiro

Jadwal maalmeed oo cibaado — a daily schedule of worship, kept on the phone.

Seven lines, ticked off each day:

| | Soomaali | English |
|---|---|---|
| 1 | Quraanka | the Quran — counted in pages |
| 2 | Adkaarta galab iyo subaxa | morning and evening adhkaar |
| 3 | Saliga Nebiga CSW | salawaat on the Prophet ﷺ |
| 4 | Digriga | dhikr |
| 5 | Astaaqfaarta | istighfaar |
| 6 | Soonka Isniinta iyo Khamiista | the Monday and Thursday fast |
| 7 | Qiyaamuleyl | the night prayer |

The targets are a starting point, not a ruling. Somebody who reads a juz a day
and somebody who reads a page both need the app to say "done" honestly, so
every number is theirs to set, lines can be switched off, and their own can be
added.

```
lib/main.dart            theme, t(), and the app
lib/models/models.dart   a deed, and a day's record
lib/data/defaults.dart   the seven, as the app first opens
lib/data/store.dart      everything the app knows, mirrored to the phone
lib/data/so.dart         every Somali word in the app, in one file
lib/data/hijri.dart      the Hijri date, worked out on the phone
lib/screens/             today, the record, the schedule, more
tools/check_phrases.py   proves the Somali map still matches the screens
tools/make_icons.py      draws the launcher icons
```

## It never goes online

There is no server, no account and no sync. What a person records about their
own worship stays on their own phone, which is the only arrangement that is
anyone's business but theirs. The build **fails** if the APK ends up asking for
the internet, so this cannot quietly stop being true.

A backup is a copy-and-paste: **More → Copy a backup** puts everything on the
clipboard, and **Restore from a backup** puts it back.

## The Hijri date

The app works the date out with the arithmetic Islamic calendar — a formula,
so it needs no data file and no network. That formula runs a day or two behind
Umm al-Qura, and people notice: a schedule that says the 8th when the mosque
says the 10th is simply wrong to the person holding it.

So the date carries an adjustment, in days, under **More**. It starts at **+2**,
which matched Umm al-Qura when this was written (September 2026). When the
months drift apart again the fix is one tap, not a new version of the app.

## Building it

Nothing is built on this machine. Push to GitHub and the workflow makes the
APK and the web build, the same way Shaqo Kaab does — see `PUSH.md`.

Before pushing, the two checks that run in CI can be run here:

```
python tools/check_phrases.py
```

`flutter analyze` and `flutter test` run in the workflow.

## What is deliberately not in it

- **No prayer times.** They need a location and a calculation method, and
  getting either wrong is worse than not offering it. The phone already has an
  app for that.
- **No notifications**, yet. They would be genuinely useful for the adhkaar,
  and are the first thing to add — but they need their own permissions and
  their own thought about how often is help and how often is nagging.
- **No streak that shames anybody.** Today never breaks the run until it is
  over: at nine in the morning almost nothing is done, and an app that said
  "0 days" then would be telling a person they had failed before the day had
  started.
