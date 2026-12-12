/// Jadwalka Aakhiro - what the app keeps.
///
/// Two things, and deliberately only two: the deeds a person has set
/// themselves, and what they did on a given day. Everything the app shows -
/// today's progress, the streak, the month - is worked out from those.
library;

/// How a deed is marked off.
enum DeedKind {
  /// Done or not done. Qiyaamuleyl, the fast.
  check,

  /// Counted up to a target. Istighfaar 100, the Quran 5 pages.
  count,
}

/// One line of the schedule.
class Deed {
  Deed({
    required this.id,
    required this.titleEn,
    required this.titleSo,
    this.kind = DeedKind.check,
    this.target = 1,
    this.unitEn = '',
    this.unitSo = '',
    this.hintEn = '',
    this.hintSo = '',
    List<int>? days,
    this.active = true,
    this.sort = 0,
  }) : days = days ?? const [1, 2, 3, 4, 5, 6, 7];

  final String id;
  String titleEn;
  String titleSo;
  DeedKind kind;

  /// For a counted deed, how many make a full day. 1 for a tick.
  int target;

  /// What is being counted - pages, times. Shown beside the number.
  String unitEn;
  String unitSo;

  /// A line under the title, for a deed that needs one word of explanation.
  String hintEn;
  String hintSo;

  /// Weekdays this deed is expected, 1 = Monday .. 7 = Sunday. The fast is
  /// Monday and Thursday, so on a Tuesday it is not counted as missed.
  List<int> days;

  bool active;
  int sort;

  bool onDay(DateTime d) => days.contains(d.weekday);

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleSo': titleSo,
        'kind': kind.name,
        'target': target,
        'unitEn': unitEn,
        'unitSo': unitSo,
        'hintEn': hintEn,
        'hintSo': hintSo,
        'days': days,
        'active': active,
        'sort': sort,
      };

  static Deed fromJson(Map<String, dynamic> j) => Deed(
        id: j['id'] as String,
        titleEn: (j['titleEn'] ?? '') as String,
        titleSo: (j['titleSo'] ?? '') as String,
        kind: (j['kind'] == 'count') ? DeedKind.count : DeedKind.check,
        target: (j['target'] as num?)?.toInt() ?? 1,
        unitEn: (j['unitEn'] ?? '') as String,
        unitSo: (j['unitSo'] ?? '') as String,
        hintEn: (j['hintEn'] ?? '') as String,
        hintSo: (j['hintSo'] ?? '') as String,
        days: ((j['days'] as List?) ?? const [1, 2, 3, 4, 5, 6, 7])
            .map((e) => (e as num).toInt())
            .toList(),
        active: (j['active'] ?? true) as bool,
        sort: (j['sort'] as num?)?.toInt() ?? 0,
      );

  Deed copy() => Deed.fromJson(toJson());

  /// The most one day can hold: the Quran stops at [kQuranMaxPages] pages,
  /// everything else is left open.
  int get maxCount => id == 'quran' ? kQuranMaxPages : 100000;
}

/// Highest daily target, and highest day's count, for the Quran.
const kQuranMaxPages = 201;

/// What was done on one day. The key is the deed id, the value is how far it
/// got: 0 or 1 for a tick, the count so far for a counted deed.
class DayLog {
  DayLog({required this.date, Map<String, int>? done}) : done = done ?? {};

  /// yyyy-MM-dd. A plain string so a day is never two days in two timezones.
  final String date;
  final Map<String, int> done;

  int of(String deedId) => done[deedId] ?? 0;

  Map<String, dynamic> toJson() => {'date': date, 'done': done};

  static DayLog fromJson(Map<String, dynamic> j) => DayLog(
        date: j['date'] as String,
        done: ((j['done'] as Map?) ?? {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
      );
}

/// yyyy-MM-dd for a date, which is how a day is named everywhere in the app.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
