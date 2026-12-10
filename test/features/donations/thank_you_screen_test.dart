import 'package:bloody/app/app.dart';
import 'package:bloody/features/home/providers/navigation_provider.dart';
import 'package:bloody/features/donations/screens/thank_you_screen.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_db.dart';
import '../../helpers/fixtures.dart';

void main() {
  useFakeDatabase();

  // The database answers outside the test's fake clock.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  ProviderContainer tabs(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ThankYouScreen)));

  Future<void> unlockFirstDonation(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    final id = await tester.runAsync(
      () => donationRepository().addDonation(donation(DateTime(2026, 2, 11))),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPrefsProvider.overrideWithValue(prefs!)],
        child: MaterialApp(
          theme: koloTheme(seed: BloodyApp.seed, brightness: Brightness.light),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            KoloLocalizations.delegate,
          ],
          home: ThankYouScreen(newDonationId: id),
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byType(FilledButton));
    await settle(tester);
    expect(find.byType(KoloAchievementUnlockScreen), findsOneWidget);
  }

  testWidgets('all achievements opens them, not the journal', (tester) async {
    await unlockFirstDonation(tester);

    await tester.tap(find.text('All achievements'));
    await settle(tester);

    final container = tabs(tester);
    expect(container.read(appTabProvider), AppTab.progress);
    expect(container.read(progressViewProvider), ProgressView.achievements);
  });

  testWidgets('closing the unlock screen goes to the journal', (tester) async {
    await unlockFirstDonation(tester);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await settle(tester);

    expect(tabs(tester).read(appTabProvider), AppTab.journal);
  });
}
