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
    expect(t.homeDaysLabel(1), startsWith('день'));
    expect(t.homeDaysLabel(3), startsWith('дні'));
    expect(t.widgetDaysLeft(22), startsWith('дні'));
    expect(t.homeDaysLabel(60), startsWith('днів'));
  });
}
