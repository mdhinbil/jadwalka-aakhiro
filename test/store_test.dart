import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jadwalka_aakhiro/data/store.dart';
import 'package:jadwalka_aakhiro/models/models.dart';

/// What the app claims about a person's worship had better be true. A streak
/// that counts a day nobody kept, or a day marked complete when the fast was
/// missed, is worse than no app: somebody would believe it.
Future<Store> freshStore() async {
  SharedPreferences.setMockInitialValues({});
  final s = Store();
  await s.initWith(await SharedPreferences.getInstance());
  return s;
}

/// The most recent day that is a given weekday. 1 = Monday.
DateTime lastWeekday(int weekday) {
  var d = DateTime.now();
  d = DateTime(d.year, d.month, d.day);
  while (d.weekday != weekday) {
    d = d.subtract(const Duration(days: 1));
  }
  return d;
}

void main() {
  test('a new phone opens on the seven', () async {
    final s = await freshStore();
    expect(s.deeds.length, 7);
    expect(s.deeds.map((d) => d.titleSo), [
      'Quraanka',
      'Adkaarta galab iyo subaxa',
      'Saliga Nebiga CSW',
      'Digriga',
      'Astaaqfaarta',
      'Soonka Isniinta iyo Khamiista',
      'Qiyaamuleyl',
    ]);
  });

  test('a tick goes on and off', () async {
    final s = await freshStore();
    final qiyaam = s.deeds.firstWhere((d) => d.id == 'qiyaam');
    final today = DateTime.now();
    expect(s.progress('qiyaam', today), 0);
    s.toggle(qiyaam, today);
    expect(s.progress('qiyaam', today), 1);
    s.toggle(qiyaam, today);
    expect(s.progress('qiyaam', today), 0);
  });

  test('a count climbs to its target and no further than sense allows', () async {
    final s = await freshStore();
    final istighfaar = s.deeds.firstWhere((d) => d.id == 'istighfaar');
    final today = DateTime.now();
    expect(istighfaar.target, 100);
    s.bump(istighfaar, today, 10);
    s.bump(istighfaar, today, 10);
    expect(s.progress('istighfaar', today), 20);
    // Somebody who did more than the target keeps the credit for it.
    s.setProgress('istighfaar', today, 150);
    expect(s.progress('istighfaar', today), 150);
    // But a day cannot be more than complete because of it.
    expect(s.dayPercent(today) <= 1.0, isTrue);
  });

  test('the fast is only expected on Monday and Thursday', () async {
    final s = await freshStore();
    final monday = lastWeekday(DateTime.monday);
    final tuesday = lastWeekday(DateTime.tuesday);
    expect(s.deedsOn(monday).any((d) => d.id == 'fast'), isTrue);
    expect(s.deedsOn(tuesday).any((d) => d.id == 'fast'), isFalse);
  });

  test('a day is complete only when everything expected is done', () async {
    final s = await freshStore();
    // A Tuesday, so the fast is not among the six expected.
    final day = lastWeekday(DateTime.tuesday);
    expect(s.dayComplete(day), isFalse);
    for (final d in s.deedsOn(day)) {
      s.setProgress(d.id, day, d.target);
    }
    expect(s.dayComplete(day), isTrue);
    expect(s.deedsOn(day).length, 6);
  });

  void keepWholeDay(Store s, DateTime day) {
    for (final d in s.deedsOn(day)) {
      s.setProgress(d.id, day, d.target);
    }
  }

  test('the streak counts back from today, and today does not break it early',
      () async {
    final s = await freshStore();
    final today = DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day);

    // Nothing done at all: no run, and today is not held against anybody.
    expect(s.streak(), 0);

    keepWholeDay(s, today.subtract(const Duration(days: 1)));
    keepWholeDay(s, today.subtract(const Duration(days: 2)));
    // Today is untouched - it is still going on - so the run is the two days
    // behind it, not zero.
    expect(s.streak(), 2);

    keepWholeDay(s, today);
    expect(s.streak(), 3);

    // A gap ends it.
    keepWholeDay(s, today.subtract(const Duration(days: 4)));
    expect(s.streak(), 3);
  });

  test('what was counted adds up over the month', () async {
    final s = await freshStore();
    final today = DateTime.now();
    s.setProgress('quran', today, 5);
    s.setProgress('quran', today.subtract(const Duration(days: 1)), 7);
    s.setProgress('quran', today.subtract(const Duration(days: 40)), 100);
    expect(s.totalFor('quran', 30), 12);
  });

  test('a removed deed leaves the past alone', () async {
    final s = await freshStore();
    final day = DateTime.now();
    s.setProgress('qiyaam', day, 1);
    s.removeDeed('qiyaam');
    expect(s.deeds.any((d) => d.id == 'qiyaam'), isFalse);
    expect(s.progress('qiyaam', day), 1);
  });

  test('a backup restores what it carried, and rubbish is refused', () async {
    final s = await freshStore();
    final day = DateTime.now();
    s.setProgress('quran', day, 3);
    s.setHijriAdjust(1);
    final backup = s.exportJson();

    s.resetEverything();
    expect(s.progress('quran', day), 0);

    expect(s.importJson('not json at all'), 'not-json');
    expect(s.importJson('{"app":"something_else"}'), 'wrong-app');

    expect(s.importJson(backup), isNull);
    expect(s.progress('quran', day), 3);
    expect(s.hijriAdjust, 1);
    expect(s.deeds.length, 7);
  });

  test('what is recorded survives the app being closed', () async {
    SharedPreferences.setMockInitialValues({});
    final first = Store();
    await first.initWith(await SharedPreferences.getInstance());
    final day = DateTime.now();
    first.setProgress('salawaat', day, 60);

    final second = Store();
    await second.initWith(await SharedPreferences.getInstance());
    expect(second.progress('salawaat', day), 60);
    expect(second.deeds.length, 7);
  });

  test('a day with nothing recorded keeps no row on disk', () async {
    final s = await freshStore();
    final day = DateTime.now();
    s.setProgress('dhikr', day, 10);
    expect(s.logs.containsKey(dayKey(day)), isTrue);
    s.setProgress('dhikr', day, 0);
    expect(s.logs.containsKey(dayKey(day)), isFalse);
  });

  test('the Quran stops at 201 pages a day', () async {
    final s = await freshStore();
    final quran = s.deeds.firstWhere((d) => d.id == 'quran');
    final day = DateTime.now();
    s.setProgress('quran', day, 604);
    expect(s.progress('quran', day), kQuranMaxPages);
    expect(quran.maxCount, 201);
    quran.target = 200;
    s.bump(quran, day, 50);
    expect(s.progress('quran', day), 201);
  });

  test('the Quran counts past 50 on a 5-page target, up to 201', () async {
    final s = await freshStore();
    final quran = s.deeds.firstWhere((d) => d.id == 'quran');
    final day = DateTime.now();
    expect(quran.target, 5);
    for (var i = 0; i < 30; i++) {
      s.bump(quran, day, 10);
    }
    expect(s.progress('quran', day), 201);
  });

  test('the seven read in Arabic, even on a phone set up before Arabic', () async {
    final s = await freshStore();
    final quran = s.deeds.firstWhere((d) => d.id == 'quran');
    expect(quran.titleIn('ar'), 'القرآن الكريم');
    expect(quran.unitIn('ar'), 'صفحات');
    expect(quran.titleIn('so'), 'Quraanka');
    final own = Deed(id: 'own_1', titleEn: 'Sadaqa', titleSo: 'Sadaqo');
    expect(own.titleIn('ar'), 'Sadaqa');
  });
}
