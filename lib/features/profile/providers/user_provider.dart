import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/features/profile/data/user_service.dart';

final userProvider = FutureProvider<User?>((ref) async {
  return UserService.getUser();
});
