import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:bloody/features/achievements/domain/achievement_category.dart';
import 'package:bloody/features/achievements/domain/achievement_service.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';

final achievementsProvider =
    FutureProvider.family<Map<String, AchievementCategory>, String>((
      ref,
      localeCode,
    ) async {
      ref.watch(donationsProvider);
      final locale = Locale(localeCode);
      final t = await AppLocalizations.delegate.load(locale);
      return AchievementService.getAchievements(t);
    });
