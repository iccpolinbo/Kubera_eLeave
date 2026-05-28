import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../data/services/auth_service.dart';
import '../../home/views/home_screen.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loginWithETicket = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  static const Color primaryColor = Color(0xFF0099CB);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showSnack('Please enter both username and password.', primaryColor);
      return;
    }

    setState(() => _isLoading = true);

    final String isELeaveUser = _loginWithETicket ? 'Y' : 'N';

    try {
      debugPrint('🔐 Logging in: username=$username, IsELeaveUser=$isELeaveUser');

      final loginResponse = await http.post(
        Uri.parse('$_baseUrl/api/auth/login'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: {
          'UserName': username,
          'Password': password,
          'IsELeaveUser': isELeaveUser,
        },
      ).timeout(const Duration(seconds: 30));

      debugPrint('📥 Status: ${loginResponse.statusCode}');
      debugPrint('📥 Body: ${loginResponse.body}');

      if (loginResponse.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(loginResponse.body);

        final bool success = body['success'] == true;
        final Map<String, dynamic> data =
            body['data'] as Map<String, dynamic>? ?? {};

        if (!success) {
          final msg = body['message'] ?? data['message'] ?? 'Login failed.';
          _showSnack(msg.toString(), Colors.red);
          return;
        }

        final String token    = data['token']      ?? '';
        final String empName  = data['empName']    ?? username;
        final String userName = data['userName']   ?? username;
        final String position = data['position']   ?? '';
        final String dept     = data['department'] ?? '';
        final String email    = data['email']      ?? '';
        final String phone    = data['phone']      ?? '';
        final String empID    = data['empID']?.toString() ?? '';

        debugPrint('✅ token=$token');
        debugPrint('✅ empName=$empName, userName=$userName');
        debugPrint('✅ position=$position, dept=$dept');
        debugPrint('✅ email=$email, phone=$phone, empID=$empID');

        await AuthService.login(
          token:    token,
          userName: userName,
          empName:  empName,
          position: position.isNotEmpty ? position : dept,
          email:    email,
          phone:    phone,
          userCode: empID,
        );

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePage()),
        );
      } else {
        debugPrint('❌ Login failed: ${loginResponse.statusCode} ${loginResponse.body}');
        _showSnack('Login failed (${loginResponse.statusCode}). Please try again.', Colors.red);
      }
    } catch (e) {
      debugPrint('❌ Exception: $e');
      _showSnack('Connection failed. Please check your network.', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // ✅ ONLY CHANGE — stops keyboard flash
      backgroundColor: const Color(0xFFFFFFFF),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(64),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.login_rounded, color: primaryColor, size: 28),
                    SizedBox(width: 8),
                    Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // ── Username ──────────────────────────────────────
                const Text('User Name',
                    style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 20)),
                const SizedBox(height: 8),
                TextField(
                  controller: _usernameController,
                  style: const TextStyle(fontSize: 15),
                  decoration: _inputDecoration(),
                ),
                const SizedBox(height: 20),

                // ── Password ──────────────────────────────────────
                const Text('Password',
                    style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 20)),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: const TextStyle(fontSize: 15),
                  decoration: _inputDecoration(
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Text(
                    'Your Password should be 8-20 characters long.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 16),

                // ── eTicket checkbox (Y / N) ───────────────────────
                Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: _loginWithETicket,
                        onChanged: (v) =>
                            setState(() => _loginWithETicket = v ?? false),
                        activeColor: primaryColor,
                        side: const BorderSide(color: Colors.grey, width: 1.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text('Login with eTicket user',
                        style:
                        TextStyle(fontSize: 14, color: Colors.black87)),
                    const SizedBox(width: 8),
                    Text(
                      '(${_loginWithETicket ? 'Y' : 'N'})',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                        _loginWithETicket ? primaryColor : Colors.black45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Login Button ──────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5),
                    )
                        : const Text('Login',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({Widget? suffix}) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFEEEEEE),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      suffixIcon: suffix,
    );
  }
}