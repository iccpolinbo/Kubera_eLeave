import 'package:shared_preferences/shared_preferences.dart';

class UserService {
  // ── TOKEN ─────────────────────────────────────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ── USER INFO ─────────────────────────────────────────────────────────────
  static Future<void> saveUserInfo({
    required String userName,
    required String position,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', userName);
    await prefs.setString('position', position);

  }

  static Future<Map<String, String>?> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final userName = prefs.getString('userName');
    final position = prefs.getString('position');
    if (userName == null || position == null) return null;
    return {'UserName': userName, 'Position': position};
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}