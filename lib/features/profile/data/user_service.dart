import 'package:bloody/core/db/database_service.dart';
import 'package:bloody/features/profile/domain/user.dart';

class UserService {
  static Future<User?> getUser() async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query('users', limit: 1);

    if (result.isEmpty) return null;

    return User.fromMap(result.first);
  }

  static Future<void> saveUser(User user) async {
    final db = await DatabaseService.getDatabase();
    final existing = await db.query('users', limit: 1);
    if (existing.isEmpty) {
      final userWithTimestamp = User(
        id: user.id,
        name: user.name,
        birthday: user.birthday,
        gender: user.gender,
        bloodType: user.bloodType,
        createdAt: user.createdAt ?? DateTime.now().toIso8601String(),
      );
      await db.insert('users', userWithTimestamp.toMap());
    } else {
      await db.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }
}
