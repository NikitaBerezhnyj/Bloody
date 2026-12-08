import 'dart:math';

import 'package:bloody/features/achievements/data/share_service.dart';
import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

extension AchievementCard on Achievement {
  KoloAchievement get card {
    final target = level;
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
}

void shareAchievement(BuildContext context, KoloAchievement achievement) {
  ShareService.shareAchievement(
    context: context,
    icon: achievement.icon,
    title: achievement.title,
    description: achievement.description,
  );
}
