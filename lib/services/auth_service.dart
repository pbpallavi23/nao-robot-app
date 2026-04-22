import 'package:nao/screens/database_helper.dart';
import 'package:nao/models/user.dart';

class AuthService {
  final DatabaseHelper _db = DatabaseHelper();

  Future<bool> login(String username, String password) async {
    final User? user = await _db.getUser(username);

    if (user == null) {
      return false;
    }

    return user.password == password;
  }

  Future<String?> register(String username, String password) async {
    try {
      final user = User(
        username: username,
        password: password,
      );

      await _db.registerUser(user);
      return null; // success
    } catch (e) {
      return e.toString();
    }
  }
}