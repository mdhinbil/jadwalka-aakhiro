import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/hijri.dart';
import '../data/store.dart';
import '../main.dart';
import '../platform/launcher_name.dart';

/// Language, the Hijri adjustment, a backup, and starting over.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final h = hijriOf(DateTime.now(), adjust: store.hijriAdjust);
        return Scaffold(
          appBar: AppBar(title: Text(t('More'))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              _Section(title: t('Language')),
              Card(
                child: Column(
                  children: [
                    RadioListTile<String>(
                      value: 'so',
                      groupValue: store.lang,
                      onChanged: (v) => store.setLang(v!),
                      title: const Text('Soomaali'),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      value: 'en',
                      groupValue: store.lang,
                      onChanged: (v) => store.setLang(v!),
                      title: const Text('English'),
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      value: 'ar',
                      groupValue: store.lang,
                      onChanged: (v) => store.setLang(v!),
                      title: const Text('العربية'),
                    ),
                  ],
                ),
              ),

              _Section(title: t('The Hijri date')),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${h.format(store.lang)} ${t('AH')}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 17, color: kGreenDeep)),
                      const SizedBox(height: 6),
                      Text(
                        t('The app works the date out on the phone. If it is a day or two off from what your mosque says, move it here.'),
                        style: const TextStyle(color: kSub, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            onPressed: () => store.setHijriAdjust(store.hijriAdjust - 1),
                            icon: const Icon(Icons.remove),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              store.hijriAdjust > 0
                                  ? '+${store.hijriAdjust}'
                                  : '${store.hijriAdjust}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 20),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: () => store.setHijriAdjust(store.hijriAdjust + 1),
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              _Section(title: t('Your record')),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.copy_all_outlined),
                      title: Text(t('Copy a backup')),
                      subtitle: Text(
                        t('Puts everything on the clipboard. Paste it somewhere safe - a note to yourself, or a message.'),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: store.exportJson()));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(t('Copied.'))),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.content_paste_go_outlined),
                      title: Text(t('Restore from a backup')),
                      subtitle: Text(
                        t('Replaces what is on this phone with what you paste in.'),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      onTap: () => _restore(context),
                    ),
                  ],
                ),
              ),

              _Section(title: t('Start again')),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.restart_alt, color: kBad),
                  title: Text(t('Clear everything'),
                      style: const TextStyle(color: kBad, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    t('Back to the seven, with the whole record wiped. This cannot be undone.'),
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  onTap: () => _reset(context),
                ),
              ),

              const SizedBox(height: 18),
              Center(
                child: Column(
                  children: [
                    Text(appNameIn(store.lang),
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: kGreenDeep.withValues(alpha: 0.8))),
                    const SizedBox(height: 2),
                    const Text('MareegTech · 1.0.0',
                        style: TextStyle(color: kSub, fontSize: 12)),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        t('Nothing you record here leaves this phone.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kSub, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _restore(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('Restore from a backup')),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: InputDecoration(hintText: t('Paste the backup here')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t('Cancel'))),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(t('Restore')),
          ),
        ],
      ),
    );
    if (text == null || text.isEmpty || !context.mounted) return;
    final problem = store.importJson(text);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(problem == null
          ? t('Restored.')
          : t('That does not look like a Jadwalka Aakhiro backup.')),
    ));
  }

  Future<void> _reset(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t('Clear everything?')),
        content: Text(t('Every day you have recorded will be gone. Copy a backup first if you want to keep it.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false), child: Text(t('Cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kBad),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t('Clear everything')),
          ),
        ],
      ),
    );
    if (yes == true) store.resetEverything();
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 8, left: 2),
        child: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 13, color: kSub, letterSpacing: 0.3)),
      );
}
