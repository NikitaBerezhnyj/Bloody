import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Ukrainian counts agree with their nouns', () {
    final t = lookupAppLocalizations(const Locale('uk'));

    expect([1, 2, 5, 21].map(t.statsTotalDonations), [
      'донація',
      'донації',
      'донацій',
      'донація',
    ]);
    expect(t.cannotDonate(1), endsWith('через 1 день'));
    expect(t.motivational5('A', 3), endsWith('3 дні!'));
    expect(t.widgetDaysLeft(22), startsWith('дні'));
    expect(t.cannotDonate(3), endsWith('через 3 дні'));
    expect(t.cannotDonate(60), endsWith('через 60 днів'));
  });
}
