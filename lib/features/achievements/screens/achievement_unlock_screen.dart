import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:bloody/features/achievements/widgets/achievement_ui.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

/// Pops with true when the user asks to see all achievements.
Route<bool> achievementUnlockRoute(List<Achievement> achievements) =>
    MaterialPageRoute<bool>(
      fullscreenDialog: true,
      builder: (context) {
        final t = AppLocalizations.of(context)!;
        return KoloAchievementUnlockScreen(
          achievements: [for (final a in achievements) a.card(t)],
          onShare: (a) => shareAchievement(context, a),
          onViewAll: () => Navigator.pop(context, true),
        );
      },
    );
