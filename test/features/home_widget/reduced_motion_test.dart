import 'package:bloody/features/home_widget/screens/widget_prompt_screen.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';

void main() {
  testWidgets('with animations off the next view replaces at once', (
    tester,
  ) async {
    final t = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          KoloLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const WidgetPromptScreen(),
      ),
    );

    await tester.tap(find.text(t.widgetPromptAdd));
    await tester.pump();
    await tester.pump();

    expect(find.text(t.widgetInstructionsTitle), findsOneWidget);
    expect(find.text(t.widgetPromptTitle), findsNothing);
  });
}
