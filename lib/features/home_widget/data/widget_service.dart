import 'package:bloody/core/time/time_service.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'dart:ui';

import 'package:home_widget/home_widget.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/domain/calculation_service.dart';

class WidgetService {
  static const _appGroupId = 'com.nikitaberezhnyj.bloody';
  static const _widgetName = 'BloodyWidget';

  static Future<void> updateWidget({
    required List<Donation> donations,
    required User? user,
    required String locale,
  }) async {
    await HomeWidget.setAppGroupId(_appGroupId);

    String daysText;
    String labelText;
    bool showIcon;

    if (donations.isEmpty) {
      showIcon = true;
      daysText = '';
      labelText = _canDonateNow(locale);
    } else {
      final daysLeft = CalculationService.calculateDaysLeft(
        donations,
        user,
        TimeService().getToday(),
      );

      if (daysLeft <= 0) {
        showIcon = true;
        daysText = '';
        labelText = _canDonateNow(locale);
      } else {
        showIcon = false;
        daysText = '$daysLeft';
        labelText = lookupAppLocalizations(
          Locale(locale),
        ).widgetDaysLeft(daysLeft);
      }
    }

    await HomeWidget.saveWidgetData('widget_days_text', daysText);
    await HomeWidget.saveWidgetData('widget_label_text', labelText);
    await HomeWidget.saveWidgetData('widget_show_icon', showIcon);

    await HomeWidget.updateWidget(androidName: _widgetName);
  }

  static String _canDonateNow(String locale) {
    return _translations['canDonateNow']?[locale] ??
        _translations['canDonateNow']!['en']!;
  }

  static const Map<String, Map<String, String>> _translations = {
    'canDonateNow': {
      'en': 'You can donate now',
      'uk': 'Можна здавати кров',
      'es': 'Puedes donar sangre',
      'fr': 'Vous pouvez donner votre sang',
    },
  };
}
