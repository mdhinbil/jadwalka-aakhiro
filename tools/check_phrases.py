"""Jadwalka Aakhiro - prove the Somali map still lines up with the code.

Two ways this drifts, both silent:
  * a phrase is reworded in a screen and its map entry becomes dead, so the
    screen quietly shows English to a Somali user;
  * a t('...') is added and never translated.

Neither is a compile error, so nothing catches them but this.

Run:  python tools/check_phrases.py
"""

import pathlib
import re
import sys

BASE = pathlib.Path(__file__).resolve().parent.parent
LIB = BASE / "lib"
MAPS = [LIB / "data" / "so.dart", LIB / "data" / "ar.dart"]

# t('some text')  - Dart single quotes, \' escapes allowed, may wrap lines.
# The lookbehind matters: without it this also matches the t( at the end of
# Text( and split(, and every Text('USD') looks like an untranslated phrase.
#
# Dart joins adjacent string literals, so a long phrase written as
#     t('one half '
#       'and the other')
# is ONE string at runtime. Matching only the first fragment reported the
# phrase as untranslated AND its map entry as dead - both wrong, and both
# pointing at a translation that was working perfectly well.
CALL = re.compile(
    r"(?<![A-Za-z0-9_])t\(\s*((?:'(?:[^'\\]|\\.)*'\s*)+)\)", re.DOTALL)
PIECE = re.compile(r"'((?:[^'\\]|\\.)*)'", re.DOTALL)
ENTRY = re.compile(r"^\s*'((?:[^'\\]|\\.)*)'\s*:\s*'((?:[^'\\]|\\.)*)'\s*,\s*$")


def unescape(text):
    return text.replace("\\'", "'").replace("\\$", "$")


def main():
    used = set()
    for path in sorted(LIB.rglob("*.dart")):
        if path in MAPS:
            continue
        for m in CALL.finditer(path.read_text(encoding="utf-8")):
            # Join the pieces the way Dart does, before looking them up.
            used.add(unescape("".join(PIECE.findall(m.group(1)))))

    bad = 0
    for MAP in MAPS:
        bad |= check(MAP, used)
    return bad


def check(MAP, used):
    translated = {}
    for line in MAP.read_text(encoding="utf-8").splitlines():
        m = ENTRY.match(line)
        if m:
            translated[unescape(m.group(1))] = unescape(m.group(2))

    dead = sorted(k for k in translated if k not in used)
    untranslated = sorted(k for k in used if k not in translated)

    print(f"{MAP.name}: {len(used)} phrases in the screens, {len(translated)} translated")

    if dead:
        print(f"\nDEAD - in the map, no longer in any screen ({len(dead)}):")
        for k in dead:
            print(f"  '{k}'")
    if untranslated:
        print(f"\nSTILL ENGLISH - used but not translated ({len(untranslated)}):")
        for k in untranslated:
            print(f"  '{k}'")

    if not dead and not untranslated:
        print("Every phrase matches. Nothing dead, nothing untranslated.")
    return 1 if (dead or untranslated) else 0


if __name__ == "__main__":
    sys.exit(main())
