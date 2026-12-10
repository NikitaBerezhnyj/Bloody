import 'package:bloody/features/donations/screens/journal_screen.dart';
import 'package:bloody/features/home/providers/navigation_provider.dart';
import 'package:bloody/features/home/screens/home_screen.dart';
import 'package:bloody/features/progress/screens/progress_screen.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return KoloTabShell(
      selectedIndex: ref.watch(appTabProvider).index,
      onSelected: (i) =>
          ref.read(appTabProvider.notifier).select(AppTab.values[i]),
      tabs: [
        (
          icon: Icons.home_rounded,
          label: t.navHome,
          screen: const HomeScreen(),
        ),
        (
          icon: Icons.list_alt_rounded,
          label: t.navJournal,
          screen: const JournalScreen(),
        ),
        (
          icon: Icons.bar_chart_rounded,
          label: t.navProgress,
          screen: const ProgressScreen(),
        ),
      ],
    );
  }
}
