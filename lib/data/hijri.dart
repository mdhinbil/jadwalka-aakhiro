/// The Hijri date, worked out on the phone.
///
/// This is the arithmetic ("tabular") Islamic calendar, which is a formula and
/// needs no data file and no network - the app has to work in flight mode, so
/// a calendar that phones home was never an option.
///
/// The formula runs a day or two behind what Saudi Arabia announces, because
/// that follows Umm al-Qura and, for some months, the sighting of the moon.
/// The difference is real and people notice it: a schedule that says the 8th
/// when the mosque says the 10th is simply wrong to the person holding it.
///
/// So the date carries an adjustment, in days, which the person sets once in
/// the settings. It starts at +2, which is what matched Umm al-Qura when this
/// was written (September 2026). When the months drift apart again, the fix is
/// one tap and does not need a new version of the app.
library;

const hijriMonthsEn = [
  'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
  'Jumada al-Ula', 'Jumada al-Akhira', 'Rajab', 'Shaban',
  'Ramadan', 'Shawwal', 'Dhul-Qadah', 'Dhul-Hijjah',
];

const hijriMonthsSo = [
  'Muxarram', 'Safar', 'Rabiicul Awwal', 'Rabiicul Aakhir',
  'Jumaadal Uulaa', 'Jumaadal Aakhir', 'Rajab', 'Shacbaan',
  'Ramadaan', 'Shawwaal', 'Dul-Qacda', 'Dul-Xijja',
];

const hijriMonthsAr = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر',
  'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان',
  'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
];

const weekdaysAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

const monthsAr = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

List<String> weekdaysIn(String lang) =>
    lang == 'so' ? weekdaysSo : lang == 'ar' ? weekdaysAr : weekdaysEn;
List<String> monthsIn(String lang) =>
    lang == 'so' ? monthsSo : lang == 'ar' ? monthsAr : monthsEn;

const weekdaysSo = ['Isniin', 'Talaado', 'Arbaco', 'Khamiis', 'Jimce', 'Sabti', 'Axad'];
const weekdaysEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

const monthsSo = [
  'Janaayo', 'Febraayo', 'Maarso', 'Abriil', 'Maajo', 'Juun',
  'Luulyo', 'Agoosto', 'Sebtembar', 'Oktoobar', 'Nofembar', 'Desembar',
];

const monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// A Hijri day, month and year.
class HijriDate {
  const HijriDate(this.day, this.month, this.year);
  final int day, month, year;

  String get monthEn => hijriMonthsEn[month - 1];
  String get monthSo => hijriMonthsSo[month - 1];

  /// "10 Rabiicul Aakhir 1448"
  String format(String lang) =>
      '$day ${lang == 'so' ? monthSo : lang == 'ar' ? hijriMonthsAr[month - 1] : monthEn} $year';

  /// The white days, the 13th, 14th and 15th - the other fast people keep.
  bool get isWhiteDay => day >= 13 && day <= 15;

  @override
  String toString() => '$day/$month/$year';

  @override
  bool operator ==(Object other) =>
      other is HijriDate && other.day == day && other.month == month && other.year == year;

  @override
  int get hashCode => Object.hash(day, month, year);
}

/// The Julian day number of a calendar date, at noon - so the answer does not
/// change with the time of day, which is the bug in every naive version of
/// this: before midday UTC it would quietly report yesterday.
int julianDayNumber(int year, int month, int day) {
  final a = (14 - month) ~/ 12;
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  return day +
      (153 * m + 2) ~/ 5 +
      365 * y +
      y ~/ 4 -
      y ~/ 100 +
      y ~/ 400 -
      32045;
}

/// The Hijri date for a calendar date, shifted by [adjust] days.
HijriDate hijriOf(DateTime date, {int adjust = 2}) {
  var l = julianDayNumber(date.year, date.month, date.day) + adjust - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final month = (24 * l) ~/ 709;
  final day = l - (709 * month) ~/ 24;
  final year = 30 * n + j - 30;
  return HijriDate(day, month, year);
}

/// "Khamiis, 25 Sebtembar 2026" - the ordinary date, in the app's language.
String formatDay(DateTime d, String lang) {
  final wd = weekdaysIn(lang)[d.weekday - 1];
  final mo = monthsIn(lang)[d.month - 1];
  return '$wd${lang == 'ar' ? '،' : ','} ${d.day} $mo ${d.year}';
}
