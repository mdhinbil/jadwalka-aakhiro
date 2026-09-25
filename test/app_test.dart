import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jadwalka_aakhiro/data/store.dart';
import 'package:jadwalka_aakhiro/main.dart';

/// The app opens, shows the seven in Somali, and a tap is recorded. Anything
/// worse than this and there is no point looking at the rest.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await store.init();
  });

  testWidgets('it opens on today, in Somali, with the seven', (tester) async {
    await tester.pumpWidget(const JadwalkaApp());
    await tester.pumpAndSettle();

    expect(find.text('Jadwalka Aakhiro'), findsOneWidget);
    expect(find.text('Quraanka'), findsOneWidget);
    expect(find.text('Astaaqfaarta'), findsOneWidget);
    expect(find.text('Qiyaamuleyl'), findsOneWidget);
    // The bottom bar is in Somali too.
    expect(find.text('Maanta'), findsWidgets);
  });

  testWidgets('ticking the night prayer is recorded', (tester) async {
    await tester.pumpWidget(const JadwalkaApp());
    await tester.pumpAndSettle();

    final today = DateTime.now();
    expect(store.progress('qiyaam', today), 0);

    await tester.tap(find.text('Qiyaamuleyl'));
    await tester.pumpAndSettle();

    expect(store.progress('qiyaam', today), 1);
  });

  testWidgets('a count goes up by its own step', (tester) async {
    await tester.pumpWidget(const JadwalkaApp());
    await tester.pumpAndSettle();

    // Istighfaar is kept a hundred a day, so it counts in tens.
    final plusTen = find.text('+10');
    expect(plusTen, findsWidgets);
    await tester.tap(plusTen.first);
    await tester.pumpAndSettle();

    final counted = store.deeds
        .where((d) => d.target >= 50)
        .map((d) => store.progress(d.id, DateTime.now()))
        .toList();
    expect(counted.any((n) => n == 10), isTrue);
  });

  testWidgets('English is one tap away and changes the screen', (tester) async {
    await tester.pumpWidget(const JadwalkaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dheeraad'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(store.lang, 'en');
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.today_outlined));
    await tester.pumpAndSettle();
    expect(find.text('The Quran'), findsOneWidget);
  });
}
