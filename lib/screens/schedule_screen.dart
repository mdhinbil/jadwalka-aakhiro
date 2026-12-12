import 'package:flutter/material.dart';
import '../data/hijri.dart';
import '../data/store.dart';
import '../main.dart';
import '../models/models.dart';

/// The schedule itself: the seven, and anything a person adds to them.
///
/// The targets are a starting point, not a ruling. Somebody who reads a juz a
/// day and somebody who reads a page both need the app to say "done" honestly,
/// so the number is theirs to set.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(t('The schedule'))),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          onPressed: () => _edit(context, null),
          icon: const Icon(Icons.add),
          label: Text(t('Add')),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            Text(
              t('Switch off anything you do not keep, and set each number to what you actually do.'),
              style: const TextStyle(color: kSub, fontSize: 13),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < store.deeds.length; i++)
              _DeedRow(deed: store.deeds[i], first: i == 0, last: i == store.deeds.length - 1),
          ],
        ),
      ),
    );
  }

  static void _edit(BuildContext context, Deed? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => _DeedEditor(existing: existing),
    );
  }
}

class _DeedRow extends StatelessWidget {
  const _DeedRow({required this.deed, required this.first, required this.last});
  final Deed deed;
  final bool first, last;

  String get _days {
    if (deed.days.length == 7) return t('Every day');
    final names = weekdaysIn(store.lang);
    return deed.days.map((d) => names[d - 1]).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final title = deed.titleIn(store.lang);
    final unit = deed.unitIn(store.lang);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        child: Row(
          children: [
            Column(
              children: [
                InkWell(
                  onTap: first ? null : () => store.moveDeed(deed.id, -1),
                  child: Icon(Icons.keyboard_arrow_up,
                      size: 20, color: first ? kLine : kSub),
                ),
                InkWell(
                  onTap: last ? null : () => store.moveDeed(deed.id, 1),
                  child: Icon(Icons.keyboard_arrow_down,
                      size: 20, color: last ? kLine : kSub),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => ScheduleScreen._edit(context, deed),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: deed.active ? kInk : kSub,
                        )),
                    const SizedBox(height: 2),
                    Text(
                      deed.kind == DeedKind.count
                          ? '${deed.target}${unit.isEmpty ? '' : ' $unit'} · $_days'
                          : _days,
                      style: const TextStyle(color: kSub, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
            // The colour comes from the theme, so this compiles on whichever
            // Flutter stable the build runner happens to have.
            Switch(
              value: deed.active,
              onChanged: (v) {
                deed.active = v;
                store.updateDeed(deed);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DeedEditor extends StatefulWidget {
  const _DeedEditor({this.existing});
  final Deed? existing;

  @override
  State<_DeedEditor> createState() => _DeedEditorState();
}

class _DeedEditorState extends State<_DeedEditor> {
  late Deed d = widget.existing?.copy() ??
      Deed(
        id: 'own_${DateTime.now().millisecondsSinceEpoch}',
        titleEn: '',
        titleSo: '',
      );
  late final _title = TextEditingController(
      text: d.titleIn(store.lang));
  late final _target = TextEditingController(text: d.target.toString());

  bool get isNew => widget.existing == null;

  void _save() {
    final text = _title.text.trim();
    if (text.isEmpty) return;
    // One box, not two: a person adding their own line writes it in their own
    // language, and the other language shows the same words rather than blank.
    if (store.lang == 'ar') {
      d.titleAr = text;
      if (d.titleEn.isEmpty || isNew) d.titleEn = text;
      if (d.titleSo.isEmpty || isNew) d.titleSo = text;
    } else if (store.lang == 'so') {
      d.titleSo = text;
      if (d.titleEn.isEmpty || isNew) d.titleEn = text;
    } else {
      d.titleEn = text;
      if (d.titleSo.isEmpty || isNew) d.titleSo = text;
    }
    d.target = d.kind == DeedKind.count
        ? (int.tryParse(_target.text.trim()) ?? 1).clamp(1, d.maxCount)
        : 1;
    if (isNew) {
      store.addDeed(d);
    } else {
      store.updateDeed(d);
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('Remove this from the schedule?')),
        content: Text(t('What you have already recorded stays as it is.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false), child: Text(t('Cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kBad),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t('Remove')),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      store.removeDeed(d.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final names = weekdaysIn(store.lang);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isNew ? t('Add to the schedule') : t('Edit'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 14),
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: t('Name')),
            ),
            const SizedBox(height: 14),
            SegmentedButton<DeedKind>(
              segments: [
                ButtonSegment(value: DeedKind.check, label: Text(t('Done or not'))),
                ButtonSegment(value: DeedKind.count, label: Text(t('Counted'))),
              ],
              selected: {d.kind},
              onSelectionChanged: (s) => setState(() => d.kind = s.first),
            ),
            if (d.kind == DeedKind.count) ...[
              const SizedBox(height: 14),
              TextField(
                controller: _target,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: t('How many make a full day'),
                  helperText: d.id == 'quran' ? t('At most 201 pages a day') : null,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(t('Which days'),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (var i = 1; i <= 7; i++)
                  FilterChip(
                    label: Text(store.lang == 'ar'
                        ? names[i - 1].substring(2)
                        : names[i - 1].substring(0, 3)),
                    selected: d.days.contains(i),
                    selectedColor: kGreenLight,
                    checkmarkColor: kGreenDeep,
                    onSelected: (on) => setState(() {
                      final days = [...d.days];
                      if (on) {
                        days.add(i);
                      } else if (days.length > 1) {
                        days.remove(i);
                      }
                      days.sort();
                      d.days = days;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (!isNew)
                  TextButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline, color: kBad),
                    label: Text(t('Remove'), style: const TextStyle(color: kBad)),
                  ),
                const Spacer(),
                FilledButton(onPressed: _save, child: Text(t('Save'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
