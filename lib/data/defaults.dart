import '../models/models.dart';

/// The seven the app starts with.
///
/// These are the topics the schedule was asked for, in the order they were
/// given, and the Somali is the wording that was given - not a translation of
/// the English back again. A person can change the targets, switch one off or
/// add their own, but this is what a new phone opens on.
///
/// The counts are the ones the seven are usually kept at: a hundred each for
/// salawaat, dhikr and istighfaar. They are a starting point, not a ruling -
/// the schedule screen changes any of them.
List<Deed> defaultDeeds() => [
      Deed(
        id: 'quran',
        titleEn: 'The Quran',
        titleSo: 'Quraanka',
        kind: DeedKind.count,
        target: 5,
        unitEn: 'pages',
        unitSo: 'bog',
        sort: 0,
      ),
      Deed(
        id: 'adhkaar',
        titleEn: 'Morning and evening adhkaar',
        titleSo: 'Adkaarta galab iyo subaxa',
        kind: DeedKind.count,
        target: 2,
        unitEn: 'of 2',
        unitSo: 'ka mid ah 2',
        hintEn: 'One for the morning, one for the evening.',
        hintSo: 'Mid subaxa, mid galabta.',
        sort: 1,
      ),
      Deed(
        id: 'salawaat',
        titleEn: 'Salawaat on the Prophet',
        titleSo: 'Saliga Nebiga CSW',
        kind: DeedKind.count,
        target: 100,
        unitEn: 'times',
        unitSo: 'jeer',
        sort: 2,
      ),
      Deed(
        id: 'dhikr',
        titleEn: 'Dhikr',
        titleSo: 'Digriga',
        kind: DeedKind.count,
        target: 100,
        unitEn: 'times',
        unitSo: 'jeer',
        sort: 3,
      ),
      Deed(
        id: 'istighfaar',
        titleEn: 'Istighfaar',
        titleSo: 'Astaaqfaarta',
        kind: DeedKind.count,
        target: 100,
        unitEn: 'times',
        unitSo: 'jeer',
        sort: 4,
      ),
      Deed(
        id: 'fast',
        titleEn: 'Fasting on Monday and Thursday',
        titleSo: 'Soonka Isniinta iyo Khamiista',
        kind: DeedKind.check,
        // Monday and Thursday only, so the other five days do not count it as
        // missed and do not break the streak.
        days: const [1, 4],
        sort: 5,
      ),
      Deed(
        id: 'qiyaam',
        titleEn: 'Night prayer',
        titleSo: 'Qiyaamuleyl',
        kind: DeedKind.check,
        sort: 6,
      ),
    ];
