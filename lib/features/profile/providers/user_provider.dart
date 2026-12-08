import 'package:bloody/features/profile/providers/user_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/profile/domain/user.dart';

final userProvider = FutureProvider<User?>((ref) async {
  return ref.watch(userRepositoryProvider).getUser();
});
