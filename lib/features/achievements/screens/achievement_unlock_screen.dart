import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:bloody/features/achievements/screens/achievements_screen.dart';
import 'package:bloody/features/achievements/widgets/achievement_ui.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

Route<void> achievementUnlockRoute(List<Achievement> achievements) =>
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (context) => KoloAchievementUnlockScreen(
        achievements: [for (final a in achievements) a.card],
        onShare: (a) => shareAchievement(context, a),
        onViewAll: () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute<void>(builder: (_) => const AchievementsScreen()),
          (route) => route.isFirst,
        ),
      ),
    );
