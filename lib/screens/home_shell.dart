import 'package:flutter/material.dart';
import '../data/store.dart';
import '../main.dart';
import 'more_screen.dart';
import 'record_screen.dart';
import 'schedule_screen.dart';
import 'today_screen.dart';

/// Four tabs, and the day is the one it opens on.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => Scaffold(
        body: IndexedStack(
          index: tab,
          children: const [
            TodayScreen(),
            RecordScreen(),
            ScheduleScreen(),
            MoreScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          backgroundColor: Colors.white,
          indicatorColor: kGreenLight,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.today_outlined),
              selectedIcon: const Icon(Icons.today),
              label: t('Today'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month),
              label: t('Record'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.checklist_outlined),
              selectedIcon: const Icon(Icons.checklist),
              label: t('Schedule'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.more_horiz),
              label: t('More'),
            ),
          ],
        ),
      ),
    );
  }
}
