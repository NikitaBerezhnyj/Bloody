import 'package:bloody/features/donations/providers/days_left_provider.dart';
import 'package:bloody/features/donations/screens/journal_screen.dart';
import 'package:bloody/features/home/providers/navigation_provider.dart';
import 'package:bloody/features/home/screens/home_screen.dart';
import 'package:bloody/features/progress/screens/progress_screen.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Material's medium window class starts at 600dp.
const _railWidth = 600.0;

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(daysLeftProvider);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final tab = ref.watch(appTabProvider);

    final wide = MediaQuery.sizeOf(context).width >= _railWidth;
    final icons = [
      Icons.home_rounded,
      Icons.list_alt_rounded,
      Icons.bar_chart_rounded,
    ];
    final labels = [t.navHome, t.navJournal, t.navProgress];
    void select(int i) =>
        ref.read(appTabProvider.notifier).select(AppTab.values[i]);

    final body = IndexedStack(
      index: tab.index,
      children: const [HomeScreen(), JournalScreen(), ProgressScreen()],
    );

    return PopScope(
      canPop: tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) select(AppTab.home.index);
      },
      child: Scaffold(
        body: wide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: tab.index,
                    onDestinationSelected: select,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (var i = 0; i < icons.length; i++)
                        NavigationRailDestination(
                          icon: Icon(icons[i]),
                          label: Text(labels[i]),
                        ),
                    ],
                  ),
                  Expanded(child: body),
                ],
              )
            : body,
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: tab.index,
                onDestinationSelected: select,
                destinations: [
                  for (var i = 0; i < icons.length; i++)
                    NavigationDestination(
                      icon: Icon(icons[i]),
                      label: labels[i],
                    ),
                ],
              ),
      ),
    );
  }
}
