import 'package:bloody/core/providers/database_provider.dart';
import 'package:bloody/features/profile/data/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.watch(databaseProvider)),
);
