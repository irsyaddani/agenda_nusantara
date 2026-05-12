import 'package:shared_preferences/shared_preferences.dart';

class PrefHelper {
  static const String _usernameKey = 'username';
  static const String _passwordKey = 'password';

  // Menyiapkan username dan password default saat aplikasi pertama kali dipakai
  static Future<void> initDefaultUser() async {
    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey(_usernameKey)) {
      await prefs.setString(_usernameKey, 'user');
    }

    if (!prefs.containsKey(_passwordKey)) {
      await prefs.setString(_passwordKey, 'user');
    }
  }

  static Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey) ?? 'user';
  }

  static Future<String> getPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_passwordKey) ?? 'user';
  }

  static Future<void> simpanAkun(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_passwordKey, password);
  }

  static Future<bool> cekLogin(String username, String password) async {
    final savedUsername = await getUsername();
    final savedPassword = await getPassword();

    return username == savedUsername && password == savedPassword;
  }
}
