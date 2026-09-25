import 'package:flutter/material.dart';
import '../data/hijri.dart';
import '../data/store.dart';
import '../main.dart';
import '../models/models.dart';

/// The record: the month at a glance, and what the counted deeds added up to.
///
/// The point of the month grid is not the score. It is that a person can see
/// three weeks of green and one bad week, and know which week it was.
class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  late DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  void _stepMonth(int by) {
    final next = DateTime(month.year, month.month + by);
    final now = DateTime.now();
    if (next.isAfter(DateTime(now.year, now.month))) return;
    setState(() => month = next);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final counted =
            store.deeds.where((d) => d.active && d.kind == DeedKind.count).toList();
        return Scaffold(
          appBar: AppBar(title: Text(t('Record'))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      value: '${store.streak()}',
                      label: t('days in a row'),
                      icon: Icons.local_fire_department,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      value: '${store.completedIn(7)}/7',
                      label: t('this week'),
                      icon: Icons.calendar_view_week,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      value: '${store.completedIn(30)}/30',
                      label: t('last 30 days'),
                      icon: Icons.event_available,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _MonthGrid(month: month, onStep: _stepMonth),
              const SizedBox(height: 18),
              Text(t('Over the last 30 days'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 10),
              for (final d in counted) _TotalRow(deed: d),
              if (counted.isEmpty)
                Text(t('Nothing counted on the schedule.'),
                    style: const TextStyle(color: kSub)),
              const SizedBox(height: 14),
              if (store.startedOn.isNotEmpty)
                Center(
                  child: Text(
                    '${t('Keeping this schedule since')} ${store.startedOn}',
                    style: const TextStyle(color: kSub, fontSize: 12.5),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.icon});
  final String value, label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: kLine),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: kGreen),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 19, color: kGreenDeep)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kSub, fontSize: 11.5)),
          ],
        ),
      );
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.onStep});
  final DateTime month;
  final void Function(int) onStep;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // Monday first, which is how a Somali week is read and also weekday 1.
    final lead = first.weekday - 1;
    final today = DateTime.now();
    final labels = store.lang == 'so'
        ? const ['I', 'T', 'A', 'K', 'J', 'S', 'A']
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kLine),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => onStep(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '${(store.lang == 'so' ? monthsSo : monthsEn)[month.month - 1]} ${month.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                onPressed: () => onStep(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (final l in labels)
                Expanded(
                  child: Center(
                    child: Text(l,
                        style: const TextStyle(
                            color: kSub, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row < ((lead + daysInMonth + 6) ~/ 7); row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: Builder(builder: (context) {
                        final n = row * 7 + col - lead + 1;
                        if (n < 1 || n > daysInMonth) return const SizedBox(height: 34);
                        final d = DateTime(month.year, month.month, n);
                        final future = d.isAfter(today);
                        final pct = future ? 0.0 : store.dayPercent(d);
                        return _DayCell(day: d, pct: pct, future: future);
                      }),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.pct, required this.future});
  final DateTime day;
  final double pct;
  final bool future;

  Color get _fill {
    if (future) return const Color(0xFFF7F9F8);
    if (pct >= 0.999) return kGood;
    if (pct >= 0.6) return const Color(0xFF6EC49A);
    if (pct > 0) return const Color(0xFFBFE3D4);
    return const Color(0xFFEFF2F0);
  }

  bool get _isToday => dayKey(day) == dayKey(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final dark = pct >= 0.6 && !future;
    return GestureDetector(
      onTap: future ? null : () => _showDay(context, day),
      child: Container(
        height: 34,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: _fill,
          borderRadius: BorderRadius.circular(8),
          border: _isToday ? Border.all(color: kGreenDeep, width: 2) : null,
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: _isToday ? FontWeight.w800 : FontWeight.w600,
              color: dark ? Colors.white : (future ? const Color(0xFFBBC6C1) : kInk),
            ),
          ),
        ),
      ),
    );
  }

  void _showDay(BuildContext context, DateTime d) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        final due = store.deedsOn(d);
        final h = hijriOf(d, adjust: store.hijriAdjust);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatDay(d, store.lang),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                Text('${h.format(store.lang)} ${t('AH')}',
                    style: const TextStyle(color: kSub, fontSize: 12.5)),
                const SizedBox(height: 14),
                for (final deed in due)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(
                          store.progress(deed.id, d) >= deed.target
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          size: 18,
                          color: store.progress(deed.id, d) >= deed.target ? kGood : kLine,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(store.lang == 'so' ? deed.titleSo : deed.titleEn,
                              style: const TextStyle(fontSize: 14)),
                        ),
                        if (deed.kind == DeedKind.count)
                          Text('${store.progress(deed.id, d)}/${deed.target}',
                              style: const TextStyle(color: kSub, fontSize: 12.5)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.deed});
  final Deed deed;

  @override
  Widget build(BuildContext context) {
    final total = store.totalFor(deed.id, 30);
    final unit = store.lang == 'so' ? deed.unitSo : deed.unitEn;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(store.lang == 'so' ? deed.titleSo : deed.titleEn,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Text('$total',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 16, color: kGreenDeep)),
          if (unit.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(unit, style: const TextStyle(color: kSub, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
