import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:bloody/features/achievements/domain/achievement_service.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final achievementsProvider = FutureProvider<Map<String, List<Achievement>>>((
  ref,
) async {
  final donations = ref.watch(donationsProvider.future);
  final user = ref.watch(userProvider.future);
  return AchievementService.categories(await donations, await user);
});
