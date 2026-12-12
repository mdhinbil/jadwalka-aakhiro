import 'package:flutter/material.dart';
import 'data/ar.dart';
import 'data/so.dart';
import 'data/store.dart';
import 'platform/launcher_name.dart';
import 'screens/home_shell.dart';

/// Jadwalka Aakhiro - a daily schedule of worship, kept on the phone.
///
/// Seven things, ticked off each day: the Quran, the morning and evening
/// adhkaar, salawaat on the Prophet, dhikr, istighfaar, the Monday and
/// Thursday fast, and the night prayer.
///
/// Same shape as the other MareegTech Flutter apps: one global [store] that is
/// a ChangeNotifier, screens that listen to it, and nothing on the network at
/// all. It works in flight mode because it never leaves the phone.

// Deep green, the colour of the app and of nothing else we make - distinct at
// a glance from Shaqo Kaab's indigo and Isguul's blue on a crowded home screen.
const kInk = Color(0xFF052E23);
const kGreen = Color(0xFF047857);
const kGreenDeep = Color(0xFF064E3B);
const kGreenLight = Color(0xFFE7F5EF);
const kGold = Color(0xFFB45309);
const kBg = Color(0xFFF4F7F5);
const kLine = Color(0xFFDCE6E0);
const kSub = Color(0xFF5B6B63);
const kGood = Color(0xFF15803D);
const kBad = Color(0xFFB91C1C);

/// The English text IS the key, so a screen reads as English in the source and
/// nothing has to be looked up to follow it. The Somali all lives in one file,
/// `data/so.dart`, which makes a wording review a single read - and a missing
/// key falls back to English rather than showing a blank.
///
/// This app opens in Somali, unlike the others: the seven topics were given in
/// Somali and that is who keeps this schedule.
String t(String en) => switch (store.lang) {
      'so' => soPhrases[en] ?? en,
      'ar' => arPhrases[en] ?? en,
      _ => en,
    };

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.init();
  // Make sure the home-screen name matches the saved language.
  setLauncherName(store.lang);
  runApp(const JadwalkaApp());
}

class JadwalkaApp extends StatelessWidget {
  const JadwalkaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => MaterialApp(
        title: appNameIn(store.lang),
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kGreen),
          scaffoldBackgroundColor: kBg,
          appBarTheme: const AppBarTheme(
            backgroundColor: kGreenDeep,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: kLine),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: kLine),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: kLine),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: kGreen,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          listTileTheme: const ListTileThemeData(iconColor: kGreen),
          dividerTheme: const DividerThemeData(color: kLine, space: 1, thickness: 1),
        ),
        // Arabic reads right to left: flip the whole app, not just the text.
        builder: (context, child) => Directionality(
          textDirection:
              store.lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: const HomeShell(),
      ),
    );
  }
}
