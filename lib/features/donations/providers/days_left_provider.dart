import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/donations/domain/calculation_service.dart';

final daysLeftProvider = FutureProvider<int>((ref) async {
  final donations = await ref.watch(donationsProvider.future);
  return CalculationService.calculateDaysLeft(donations);
});
