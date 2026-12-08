import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WidgetPromptService {
  WidgetPromptService(this._prefs);

  final SharedPreferences _prefs;
  static const _shownKey = 'widget_prompt_shown';
  static const _hasDonationKey = 'widget_prompt_has_donation';

  Future<void> markHasDonation() async {
    await _prefs.setBool(_hasDonationKey, true);
  }

  bool shouldShow() {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    final alreadyShown = _prefs.getBool(_shownKey) ?? false;
    final hasDonation = _prefs.getBool(_hasDonationKey) ?? false;
    return hasDonation && !alreadyShown;
  }

  Future<void> markShown() async {
    await _prefs.setBool(_shownKey, true);
  }

  Future<void> cleanShown() async {
    await _prefs.remove(_shownKey);
    await _prefs.remove(_hasDonationKey);
  }
}
