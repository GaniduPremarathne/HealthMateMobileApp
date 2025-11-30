import 'database_helper.dart';
import '../models/user.dart';

class AuthHelper {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<bool> emailExists(String email) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        'users',
        where: 'LOWER(email) = ?',
        whereArgs: [email.toLowerCase()],
      );
      return result.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<void> insertUser(String name, String email, String password) async {
    try {
      final db = await _dbHelper.database;
      final user = AppUser(name: name, email: email, password: password);
      await db.insert('users', user.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<AppUser?> login(String email, String password) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.toLowerCase(), password],
    );
    if (result.isEmpty) return null;
    return AppUser.fromMap(result.first);
  }
}
