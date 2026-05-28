import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static bool _isLoggedIn = false;

  // ─── Login State ───────────────────────────────────────────────
  static Future<bool> get isLoggedIn async {
    try {
      final value = await _storage.read(key: 'isLoggedIn');
      _isLoggedIn = value == 'true';
      return _isLoggedIn;
    } catch (e) {
      debugPrint("❌ AuthService.isLoggedIn: Error - $e");
      _isLoggedIn = false;
      return false;
    }
  }

  static bool get isLoggedInSync => _isLoggedIn;

  static Future<void> login({
    required String token,
    required String userName,
    required String position,
    String? empName,
    String? userFullName,
    String? email,
    String? phone,
    String? userCode, // ← empID stored here
  }) async {
    try {
      _isLoggedIn = true;
      await _storage.write(key: 'isLoggedIn', value: 'true');
      await _storage.write(key: 'token',      value: token);
      await _storage.write(key: 'userName',   value: userName);
      await _storage.write(key: 'position',   value: position);
      await _storage.write(key: 'empName',    value: empName ?? userName);
      await _storage.write(key: 'email',      value: email   ?? '');
      await _storage.write(key: 'phone',      value: phone   ?? '');
      await _storage.write(key: 'userCode',   value: userCode ?? ''); // ✅ empID
      if (userFullName != null) await _storage.write(key: 'userFullName', value: userFullName);
      debugPrint("✅ AuthService.login(): userName=$userName, empName=$empName, position=$position, userCode=$userCode");
    } catch (e) {
      debugPrint("❌ AuthService.login(): Error - $e");
    }
  }

  // ─── Get User Info ─────────────────────────────────────────────
  static Future<Map<String, String>> getUserInfo() async {
    try {
      final empName  = await _storage.read(key: 'empName')   ?? '';
      final userName = await _storage.read(key: 'userName')  ?? '';
      final position = await _storage.read(key: 'position')  ?? '';
      final email    = await _storage.read(key: 'email')     ?? '';
      final phone    = await _storage.read(key: 'phone')     ?? '';
      final userCode = await _storage.read(key: 'userCode')  ?? '';

      final displayName = empName.isNotEmpty ? empName : (userName.isNotEmpty ? userName : 'User Name');
      final displayPos  = position.isNotEmpty ? position : 'Position';

      debugPrint("📱 getUserInfo: displayName=$displayName, position=$displayPos, email=$email, phone=$phone, userCode=$userCode");

      return {
        'UserName': displayName,
        'Position': displayPos,
        'Email':    email,
        'Phone':    phone,
        'UserCode': userCode, // ✅ empID accessible here too
      };
    } catch (e) {
      debugPrint("❌ AuthService.getUserInfo(): Error - $e");
      return {'UserName': 'User Name', 'Position': 'Position', 'Email': '', 'Phone': '', 'UserCode': ''};
    }
  }

  // ─── Individual getters ────────────────────────────────────────
  static Future<String?> getToken() async {
    try { return await _storage.read(key: 'token'); }
    catch (e) { debugPrint("❌ AuthService.getToken(): Error - $e"); return null; }
  }

  static Future<String> getEmpName() async =>
      await _storage.read(key: 'empName') ?? '';

  static Future<String> getPosition() async =>
      await _storage.read(key: 'position') ?? '';

  static Future<String> getEmail() async =>
      await _storage.read(key: 'email') ?? '';

  static Future<String> getPhone() async =>
      await _storage.read(key: 'phone') ?? '';

  // ✅ Returns the empID saved during login
  static Future<String> getUserCode() async =>
      await _storage.read(key: 'userCode') ?? '';

  // ─── Logout ────────────────────────────────────────────────────
  static Future<void> logout() async {
    try {
      _isLoggedIn = false;
      await _storage.deleteAll();
      debugPrint("✅ AuthService.logout(): cleared all storage");
    } catch (e) {
      debugPrint("❌ AuthService.logout(): Error - $e");
    }
  }
}