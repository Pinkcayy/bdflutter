import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  /// LOGIN
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final data = await ApiService.postJson(
      '/auth/login',
      {
        'email': email.trim(),
        'password': password,
      },
      authRequired: false,
    );

    final token = data['token']?.toString() ?? '';
    if (token.isEmpty) {
      throw ApiException(
        statusCode: 401,
        message: 'Credenciales inválidas o token no recibido',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);

    return token;
  }

  /// REGISTER
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
  }) async {
    await ApiService.postJson(
      '/auth/register',
      {
        'firstname': firstName.trim(),
        'lastname': lastName.trim(),
        'email': email.trim(),
        'password': password,
        'role': role.trim(),
      },
      authRequired: false,
    );
  }

  /// USUARIO AUTENTICADO
  Future<User> getCurrentUser() async {
    final data = await ApiService.getJson(
      '/auth/me',
      authRequired: true,
    );
    return User.fromJson(data);
  }

  /// LOGOUT
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');

    // opcional: limpiar todo si en el futuro guardas más datos
    // await prefs.clear();
  }

  /// TOKEN GUARDADO
  Future<String?> getSavedToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
}
