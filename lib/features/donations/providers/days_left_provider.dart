import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/donations/domain/calculation_service.dart';

final daysLeftProvider = FutureProvider<int>((ref) async {
  final donations = ref.watch(donationsProvider.future);
  final user = ref.watch(userProvider.future);
  return CalculationService.calculateDaysLeft(await donations, await user);
});
