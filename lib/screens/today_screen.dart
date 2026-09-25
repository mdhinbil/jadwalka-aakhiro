import 'package:flutter/material.dart';
import '../data/hijri.dart';
import '../data/store.dart';
import '../main.dart';
import '../models/models.dart';

/// The day itself: what is expected today, and how much of it is done.
///
/// The day can be stepped back, because people mark up the evening's worship
/// the next morning. It cannot be stepped forward past today - ticking off
/// tomorrow's Quran is not a thing anybody needs to do.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime day = DateTime.now();

  bool get isToday => dayKey(day) == dayKey(DateTime.now());

  void _step(int days) {
    final next = day.add(Duration(days: days));
    if (next.isAfter(DateTime.now())) return;
    setState(() => day = next);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final due = store.deedsOn(day);
        final pct = store.dayPercent(day);
        return Scaffold(
          appBar: AppBar(
            title: Text(t('Jadwalka Aakhiro')),
            actions: [
              if (!isToday)
                TextButton(
                  onPressed: () => setState(() => day = DateTime.now()),
                  child: Text(t('Today'),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              _DayHeader(day: day, pct: pct, onStep: _step, canGoForward: !isToday),
              const SizedBox(height: 14),
              for (final d in due) _DeedTile(deed: d, day: day),
              if (due.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    t('Nothing is on the schedule for this day.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kSub),
                  ),
                ),
              const SizedBox(height: 8),
              _StreakLine(),
            ],
          ),
        );
      },
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.pct,
    required this.onStep,
    required this.canGoForward,
  });

  final DateTime day;
  final double pct;
  final void Function(int) onStep;
  final bool canGoForward;

  @override
  Widget build(BuildContext context) {
    final h = hijriOf(day, adjust: store.hijriAdjust);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kGreenDeep, kGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Arrow(icon: Icons.chevron_left, onTap: () => onStep(-1)),
                    const SizedBox(width: 4),
                    _Arrow(
                      icon: Icons.chevron_right,
                      onTap: canGoForward ? () => onStep(1) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  formatDay(day, store.lang),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  '${h.format(store.lang)} ${t('AH')}',
                  style: const TextStyle(color: Color(0xFFBFE3D4), fontSize: 13),
                ),
                if (h.isWhiteDay) ...[
                  const SizedBox(height: 6),
                  _Chip(text: t('One of the white days')),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: pct,
                    strokeWidth: 7,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
                Text(
                  '${(pct * 100).round()}%',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: onTap == null ? 0.08 : 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon,
            size: 20, color: Colors.white.withValues(alpha: onTap == null ? 0.3 : 1)),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
      );
}

/// One deed. A tick is the whole row; a count has its own buttons, because
/// tapping a row a hundred times is not a design.
class _DeedTile extends StatelessWidget {
  const _DeedTile({required this.deed, required this.day});
  final Deed deed;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final done = store.progress(deed.id, day);
    final full = done >= deed.target;
    final title = store.lang == 'so' ? deed.titleSo : deed.titleEn;
    final hint = store.lang == 'so' ? deed.hintSo : deed.hintEn;
    final unit = store.lang == 'so' ? deed.unitSo : deed.unitEn;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: deed.kind == DeedKind.check ? () => store.toggle(deed, day) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: full ? kGood : kGreenLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  full ? Icons.check : Icons.circle_outlined,
                  size: 19,
                  color: full ? Colors.white : kGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: full ? kGood : kInk,
                        )),
                    if (deed.kind == DeedKind.count) ...[
                      const SizedBox(height: 3),
                      Text('$done / ${deed.target}${unit.isEmpty ? '' : ' $unit'}',
                          style: const TextStyle(color: kSub, fontSize: 12.5)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (done / deed.target).clamp(0.0, 1.0),
                          minHeight: 5,
                          backgroundColor: kGreenLight,
                          valueColor: AlwaysStoppedAnimation(full ? kGood : kGreen),
                        ),
                      ),
                    ] else if (hint.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(hint, style: const TextStyle(color: kSub, fontSize: 12.5)),
                    ],
                  ],
                ),
              ),
              if (deed.kind == DeedKind.count) _CountButtons(deed: deed, day: day),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountButtons extends StatelessWidget {
  const _CountButtons({required this.deed, required this.day});
  final Deed deed;
  final DateTime day;

  /// A hundred istighfaar is not counted one tap at a time, and it is not
  /// counted in tens either when somebody just wants to say "done". So: one,
  /// ten, and a long press to type the number or finish it off.
  int get _big => deed.target >= 50 ? 10 : 1;

  Future<void> _ask(BuildContext context) async {
    final controller =
        TextEditingController(text: store.progress(deed.id, day).toString());
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(store.lang == 'so' ? deed.titleSo : deed.titleEn),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(labelText: t('How many?')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, deed.target),
            child: Text(t('All of it')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('Cancel')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text.trim()) ?? 0),
            child: Text(t('Save')),
          ),
        ],
      ),
    );
    if (value != null) store.setProgress(deed.id, day, value);
  }

  @override
  Widget build(BuildContext context) {
    final done = store.progress(deed.id, day);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: done > 0 ? () => store.bump(deed, day, -_big) : null,
          icon: const Icon(Icons.remove_circle_outline),
          visualDensity: VisualDensity.compact,
          tooltip: '-$_big',
        ),
        InkWell(
          onTap: () => store.bump(deed, day, _big),
          onLongPress: () => _ask(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: kGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('+$_big',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

class _StreakLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final n = store.streak();
    if (n == 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          t('Keep every line today and the run starts tomorrow.'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: kSub, fontSize: 13),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: kGreenLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.local_fire_department, color: kGold, size: 20),
          const SizedBox(width: 8),
          Text(
            '$n ${n == 1 ? t('day in a row') : t('days in a row')}',
            style: const TextStyle(fontWeight: FontWeight.w700, color: kGreenDeep),
          ),
        ],
      ),
    );
  }
}
