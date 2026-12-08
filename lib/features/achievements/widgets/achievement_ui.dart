import 'package:kolo_backup/kolo_backup.dart';
import 'dart:math';

import 'package:bloody/app/app.dart';
import 'package:bloody/features/achievements/widgets/achievement_share_card.dart';
import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

extension AchievementCard on Achievement {
  KoloAchievement card(AppLocalizations t) {
    final target = level;
    final (title, description) = _texts(t);
    return KoloAchievement(
      icon: icon,
      title: title,
      description: description,
      achieved: achieved,
      badge: target?.toString(),
      progress: target == null ? null : min(donations / target, 1),
      progressText: target == null
          ? null
          : '${min(donations, target)} / $target',
    );
  }

  (String, String) _texts(AppLocalizations t) => switch (id) {
    'wholeBlood_1' => (
      t.achievementWholeBlood1,
      t.achievementWholeBlood1Description,
    ),
    'wholeBlood_3' => (
      t.achievementWholeBlood3,
      t.achievementWholeBlood3Description,
    ),
    'wholeBlood_5' => (
      t.achievementWholeBlood5,
      t.achievementWholeBlood5Description,
    ),
    'wholeBlood_10' => (
      t.achievementWholeBlood10,
      t.achievementWholeBlood10Description,
    ),
    'wholeBlood_25' => (
      t.achievementWholeBlood25,
      t.achievementWholeBlood25Description,
    ),
    'wholeBlood_50' => (
      t.achievementWholeBlood50,
      t.achievementWholeBlood50Description,
    ),
    'wholeBlood_100' => (
      t.achievementWholeBlood100,
      t.achievementWholeBlood100Description,
    ),
    'plasma_1' => (t.achievementPlasma1, t.achievementPlasma1Description),
    'plasma_3' => (t.achievementPlasma3, t.achievementPlasma3Description),
    'plasma_5' => (t.achievementPlasma5, t.achievementPlasma5Description),
    'plasma_10' => (t.achievementPlasma10, t.achievementPlasma10Description),
    'plasma_25' => (t.achievementPlasma25, t.achievementPlasma25Description),
    'plasma_50' => (t.achievementPlasma50, t.achievementPlasma50Description),
    'plasma_100' => (t.achievementPlasma100, t.achievementPlasma100Description),
    'platelets_1' => (
      t.achievementPlatelets1,
      t.achievementPlatelets1Description,
    ),
    'platelets_3' => (
      t.achievementPlatelets3,
      t.achievementPlatelets3Description,
    ),
    'platelets_5' => (
      t.achievementPlatelets5,
      t.achievementPlatelets5Description,
    ),
    'platelets_10' => (
      t.achievementPlatelets10,
      t.achievementPlatelets10Description,
    ),
    'platelets_25' => (
      t.achievementPlatelets25,
      t.achievementPlatelets25Description,
    ),
    'platelets_50' => (
      t.achievementPlatelets50,
      t.achievementPlatelets50Description,
    ),
    'platelets_100' => (
      t.achievementPlatelets100,
      t.achievementPlatelets100Description,
    ),
    'universal' => (t.achievementUniversal, t.achievementUniversalDescription),
    'holiday_donor' => (
      t.achievementHolidayDonor,
      t.achievementHolidayDonorDescription,
    ),
    'early_bird' => (t.achievementEarlyBird, t.achievementEarlyBirdDescription),
    _ => throw StateError('No texts for the achievement $id'),
  };
}

String achievementCategoryName(AppLocalizations t, String category) =>
    switch (category) {
      'wholeBlood' => t.donationWholeBlood,
      'plasma' => t.donationPlasma,
      'platelets' => t.donationPlatelets,
      _ => t.achievementOtherTitle,
    };

void shareAchievement(BuildContext context, KoloAchievement achievement) {
  final t = AppLocalizations.of(context)!;

  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => KoloShareCardScreen(
        title: t.shareAchievementTitle,
        fileName: 'bloody_achievement',
        text: t.shareAchievementText(achievement.title),
        card: Theme(
          data: koloTheme(seed: BloodyApp.seed, brightness: Brightness.light),
          child: Material(
            type: MaterialType.transparency,
            child: AchievementShareCard(
              icon: achievement.icon,
              title: achievement.title,
              description: achievement.description,
            ),
          ),
        ),
      ),
    ),
  );
}
