import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:prototype/Services/Data%20Models/user_model.dart';
import 'database.dart';

class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final FlutterSecureStorage _storage = FlutterSecureStorage();

  // Initialize the database
  Future<void> init() async {
    await _dbHelper.init();
  }

  Future<bool> login(String username, String password) async {
    final user = await _dbHelper.getUser(username);

    if (user != null && user['password'] == password) {
      await _storage.write(key: 'userId', value: user['id'].toString());
      await _storage.write(key: 'userType', value: user['user_type']);
      await _storage.write(key: 'username', value: user['username']);
      return true;
    }
    return false;
  }

  Future<bool> registerClient(User user) async {
    try {
      // Check if user already exists
      final existingUser = await _dbHelper.getUser(user.username);
      if (existingUser != null) {
        return false; // User already exists
      }

      await _dbHelper.insertUser(user.toMap());
      return true;
    } catch (e) {
      print('Registration error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }

  Future<String?> getCurrentUserType() async {
    return await _storage.read(key: 'userType');
  }

  Future<int?> getCurrentUserId() async {
    final userId = await _storage.read(key: 'userId');
    return userId != null ? int.parse(userId) : null;
  }

  Future<String?> getCurrentUsername() async {
    return await _storage.read(key: 'username');
  }
}
