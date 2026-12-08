import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:bloody/features/achievements/domain/achievement_service.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final achievementsProvider = FutureProvider<Map<String, List<Achievement>>>((
  ref,
) {
  ref.watch(donationsProvider);
  return AchievementService.getAchievements();
});
