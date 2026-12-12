import 'package:flutter_test/flutter_test.dart';
import 'package:jadwalka_aakhiro/data/hijri.dart';

/// The date at the top of the screen. It was wrong once on another app - it
/// said the 8th on a day that was the 10th - and the reason was the two things
/// pinned down here: the adjustment, and the time of day.
void main() {
  test('the default adjustment matches what Umm al-Qura said in September 2026',
      () {
    // 21 September 2026 was 10 Rabi al-Thani 1448 on Umm al-Qura, which is the
    // calendar people around the user actually follow.
    final d = hijriOf(DateTime(2026, 9, 21));
    expect(d.day, 10);
    expect(d.month, 4);
    expect(d.year, 1448);
    expect(d.monthSo, 'Rabiicul Aakhir');
  });

  test('the date does not change with the time of day', () {
    final morning = hijriOf(DateTime(2026, 9, 21, 6, 30));
    final night = hijriOf(DateTime(2026, 9, 21, 23, 45));
    expect(morning, night);
  });

  test('the adjustment moves the date by whole days', () {
    final base = hijriOf(DateTime(2026, 9, 21), adjust: 0);
    final plusTwo = hijriOf(DateTime(2026, 9, 21), adjust: 2);
    expect(plusTwo.day - base.day, 2);
  });

  test('a day later is a day later, across a month end', () {
    // 1448-04-30 is the last of Rabi al-Thani on this reckoning.
    var d = DateTime(2026, 9, 21);
    var seen = hijriOf(d);
    for (var i = 0; i < 400; i++) {
      d = d.add(const Duration(days: 1));
      final next = hijriOf(d);
      final rolled = next.day == 1 && next != seen;
      expect(next.day == seen.day + 1 || rolled, isTrue,
          reason: 'went from $seen to $next on $d');
      seen = next;
    }
  });

  test('the white days are the 13th, 14th and 15th', () {
    expect(const HijriDate(12, 4, 1448).isWhiteDay, isFalse);
    expect(const HijriDate(13, 4, 1448).isWhiteDay, isTrue);
    expect(const HijriDate(15, 4, 1448).isWhiteDay, isTrue);
    expect(const HijriDate(16, 4, 1448).isWhiteDay, isFalse);
  });

  test('the ordinary date reads in both languages', () {
    final d = DateTime(2026, 9, 21); // a Monday
    expect(formatDay(d, 'so'), 'Isniin, 21 Sebtembar 2026');
    expect(formatDay(d, 'en'), 'Monday, 21 September 2026');
    expect(formatDay(d, 'ar'), 'الاثنين، 21 سبتمبر 2026');
  });
}
