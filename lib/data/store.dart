import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../platform/launcher_name.dart';
import 'defaults.dart';

/// Everything Jadwalka Aakhiro knows, held in memory and mirrored to disk.
///
/// Keys are prefixed `ja_` so the app can share a phone with the other
/// MareegTech apps without colliding. There is no server and no account: what
/// a person records about their own worship stays on their own phone, which is
/// the only arrangement that is anyone's business but theirs.
class Store extends ChangeNotifier {
  static const kDeeds = 'ja_deeds';
  static const kLogs = 'ja_logs';
  static const kSettings = 'ja_settings';

  late SharedPreferences _sp;

  List<Deed> deeds = [];

  /// Keyed by yyyy-MM-dd. Only days something was recorded on are kept.
  Map<String, DayLog> logs = {};

  String lang = 'so';

  /// Days to shift the Hijri date by. See data/hijri.dart for why this exists.
  int hijriAdjust = 2;

  /// Shown on the record screen - "since 25 Sebtembar 2026".
  String startedOn = '';

  bool get isEmpty => deeds.isEmpty;

  Future<void> init() async {
    _sp = await SharedPreferences.getInstance();
    _load();
  }

  /// For the tests: the same object, on a prefs map set up by the test.
  @visibleForTesting
  Future<void> initWith(SharedPreferences sp) async {
    _sp = sp;
    _load();
  }

  void _load() {
    // Start from the defaults every time. The store outlives a reload in the
    // tests, and a value left over from the last one is a test that passes for
    // the wrong reason.
    logs = {};
    lang = 'so';
    hijriAdjust = 2;
    startedOn = '';

    final rawDeeds = _sp.getString(kDeeds);
    if (rawDeeds == null || rawDeeds.isEmpty) {
      // A new phone opens on the seven, not on an empty list with a shrug.
      deeds = defaultDeeds();
      startedOn = dayKey(DateTime.now());
      _saveDeeds();
      _saveSettings();
    } else {
      deeds = (jsonDecode(rawDeeds) as List)
          .map((e) => Deed.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final rawLogs = _sp.getString(kLogs);
    if (rawLogs != null && rawLogs.isNotEmpty) {
      logs = (jsonDecode(rawLogs) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, DayLog.fromJson(v as Map<String, dynamic>)),
      );
    }

    final rawSettings = _sp.getString(kSettings);
    if (rawSettings != null && rawSettings.isNotEmpty) {
      final s = jsonDecode(rawSettings) as Map<String, dynamic>;
      lang = (s['lang'] ?? 'so') as String;
      hijriAdjust = (s['hijriAdjust'] as num?)?.toInt() ?? 2;
      startedOn = (s['startedOn'] ?? startedOn) as String;
    }
    _sortDeeds();
  }

  void _sortDeeds() => deeds.sort((a, b) => a.sort.compareTo(b.sort));

  void _saveDeeds() =>
      _sp.setString(kDeeds, jsonEncode(deeds.map((d) => d.toJson()).toList()));

  void _saveLogs() => _sp.setString(
      kLogs, jsonEncode(logs.map((k, v) => MapEntry(k, v.toJson()))));

  void _saveSettings() => _sp.setString(
      kSettings,
      jsonEncode({'lang': lang, 'hijriAdjust': hijriAdjust, 'startedOn': startedOn}));

  /* ----------------------------------------------------------- settings */

  void setLang(String v) {
    lang = v;
    setLauncherName(v);
    _saveSettings();
    notifyListeners();
  }

  void setHijriAdjust(int v) {
    hijriAdjust = v.clamp(-3, 3);
    _saveSettings();
    notifyListeners();
  }

  /* -------------------------------------------------------------- deeds */

  /// The deeds expected on a given day, in order. The Monday-and-Thursday
  /// fast is simply not on the list the other five days.
  List<Deed> deedsOn(DateTime day) =>
      deeds.where((d) => d.active && d.onDay(day)).toList();

  void addDeed(Deed d) {
    d.sort = deeds.isEmpty ? 0 : deeds.map((e) => e.sort).reduce((a, b) => a > b ? a : b) + 1;
    deeds.add(d);
    _saveDeeds();
    notifyListeners();
  }

  void updateDeed(Deed d) {
    final i = deeds.indexWhere((e) => e.id == d.id);
    if (i >= 0) deeds[i] = d;
    _sortDeeds();
    _saveDeeds();
    notifyListeners();
  }

  /// Removing a deed leaves what was already recorded against it alone: the
  /// past is what happened, and a day that was complete stays complete.
  void removeDeed(String id) {
    deeds.removeWhere((e) => e.id == id);
    _saveDeeds();
    notifyListeners();
  }

  void moveDeed(String id, int by) {
    final i = deeds.indexWhere((e) => e.id == id);
    final j = i + by;
    if (i < 0 || j < 0 || j >= deeds.length) return;
    final tmp = deeds[i];
    deeds[i] = deeds[j];
    deeds[j] = tmp;
    for (var k = 0; k < deeds.length; k++) {
      deeds[k].sort = k;
    }
    _saveDeeds();
    notifyListeners();
  }

  /* ------------------------------------------------------------ the day */

  int progress(String deedId, DateTime day) => logs[dayKey(day)]?.of(deedId) ?? 0;

  void setProgress(String deedId, DateTime day, int value) {
    final key = dayKey(day);
    final log = logs.putIfAbsent(key, () => DayLog(date: key));
    if (deedId == 'quran' && value > kQuranMaxPages) value = kQuranMaxPages;
    if (value <= 0) {
      log.done.remove(deedId);
    } else {
      log.done[deedId] = value;
    }
    if (log.done.isEmpty) logs.remove(key);
    _saveLogs();
    notifyListeners();
  }

  void toggle(Deed d, DateTime day) =>
      setProgress(d.id, day, progress(d.id, day) >= d.target ? 0 : d.target);

  void bump(Deed d, DateTime day, int by) {
    // The Quran can go past its target all the way to its cap (201 pages);
    // anything else stops at ten times its target.
    final top = d.id == 'quran'
        ? d.maxCount
        : (d.target * 10 < d.maxCount ? d.target * 10 : d.maxCount);
    final next = (progress(d.id, day) + by).clamp(0, top);
    setProgress(d.id, day, next);
  }

  /* ----------------------------------------------------------- the score */

  /// How much of a day was kept, 0..1. A day with nothing expected - which
  /// cannot happen while any deed runs every day - counts as kept, because
  /// nothing was missed.
  double dayPercent(DateTime day) {
    final due = deedsOn(day);
    if (due.isEmpty) return 1;
    var sum = 0.0;
    for (final d in due) {
      final p = progress(d.id, day);
      sum += (p / d.target).clamp(0.0, 1.0);
    }
    return sum / due.length;
  }

  bool dayComplete(DateTime day) => dayPercent(day) >= 0.999;

  /// How many days in a row are complete, counting back from today.
  ///
  /// Today only breaks the streak once it is over: at nine in the morning
  /// almost nothing is done yet, and an app that said "0 days" then would be
  /// telling a person they had failed before the day had started. So if today
  /// is not complete the count starts at yesterday.
  int streak({DateTime? from}) {
    var day = from ?? DateTime.now();
    day = DateTime(day.year, day.month, day.day);
    if (!dayComplete(day)) day = day.subtract(const Duration(days: 1));
    var n = 0;
    // A person cannot have kept the schedule before they installed the app.
    while (n < 3650 && dayComplete(day)) {
      n++;
      day = day.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Days in the last [days] that were complete.
  int completedIn(int days, {DateTime? to}) {
    var day = to ?? DateTime.now();
    day = DateTime(day.year, day.month, day.day);
    var n = 0;
    for (var i = 0; i < days; i++) {
      if (dayComplete(day.subtract(Duration(days: i)))) n++;
    }
    return n;
  }

  /// What was counted for one deed over a stretch of days - 340 pages of the
  /// Quran this month, which is the number worth seeing.
  int totalFor(String deedId, int days, {DateTime? to}) {
    var day = to ?? DateTime.now();
    day = DateTime(day.year, day.month, day.day);
    var n = 0;
    for (var i = 0; i < days; i++) {
      n += progress(deedId, day.subtract(Duration(days: i)));
    }
    return n;
  }

  /* ---------------------------------------------------------- the whole lot */

  /// Everything, as text. The only way anything leaves the phone is if the
  /// person themselves copies this out.
  String exportJson() => jsonEncode({
        'app': 'jadwalka_aakhiro',
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'settings': {'lang': lang, 'hijriAdjust': hijriAdjust, 'startedOn': startedOn},
        'deeds': deeds.map((d) => d.toJson()).toList(),
        'logs': logs.map((k, v) => MapEntry(k, v.toJson())),
      });

  /// Returns null when it worked, or a reason it did not.
  String? importJson(String text) {
    Map<String, dynamic> j;
    try {
      j = jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return 'not-json';
    }
    if (j['app'] != 'jadwalka_aakhiro') return 'wrong-app';
    try {
      deeds = ((j['deeds'] as List?) ?? [])
          .map((e) => Deed.fromJson(e as Map<String, dynamic>))
          .toList();
      logs = ((j['logs'] as Map?) ?? {}).map(
        (k, v) => MapEntry(k as String, DayLog.fromJson(v as Map<String, dynamic>)),
      );
      final s = (j['settings'] as Map?) ?? {};
      lang = (s['lang'] ?? lang) as String;
      hijriAdjust = (s['hijriAdjust'] as num?)?.toInt() ?? hijriAdjust;
      startedOn = (s['startedOn'] ?? startedOn) as String;
    } catch (_) {
      return 'broken';
    }
    if (deeds.isEmpty) deeds = defaultDeeds();
    _sortDeeds();
    _saveDeeds();
    _saveLogs();
    _saveSettings();
    notifyListeners();
    return null;
  }

  /// Back to the seven, with the record cleared.
  void resetEverything() {
    deeds = defaultDeeds();
    logs = {};
    startedOn = dayKey(DateTime.now());
    _saveDeeds();
    _saveLogs();
    _saveSettings();
    notifyListeners();
  }
}

final store = Store();
