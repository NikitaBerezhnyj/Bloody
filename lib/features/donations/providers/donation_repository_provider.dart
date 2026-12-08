import 'package:bloody/core/providers/database_provider.dart';
import 'package:bloody/features/donations/data/donation_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final donationRepositoryProvider = Provider<DonationRepository>(
  (ref) => DonationRepository(ref.watch(databaseProvider)),
);
