import 'package:shared_preferences/shared_preferences.dart';

/// Autenticação simples com credenciais fixas.
///
/// Usuário: 1111  |  Senha: 1111
class AuthService {
  static const String _validUser = '1111';
  static const String _validPassword = '1111';
  static const String _loggedKey = 'is_logged_in';

  /// Valida as credenciais informadas.
  bool validate(String user, String password) {
    return user.trim() == _validUser && password.trim() == _validPassword;
  }

  Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedKey, value);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedKey) ?? false;
  }

  Future<void> logout() async {
    await setLoggedIn(false);
  }
}
