import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _initialized = false;

  bool get isAuthenticated => _user != null;
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get initialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;

    _isLoading = true;
    notifyListeners();
    try {
      final token = await _authService.getSavedToken();
      if (token != null && token.isNotEmpty) {
        _user = await _authService.getCurrentUser();
      }
    } catch (_) {
      // Si falla, simplemente no autenticamos al usuario
    } finally {
      _isLoading = false;
      _initialized = true;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.login(email: email, password: password);
      _user = await _authService.getCurrentUser();
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _mapError(e);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        role: role,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _mapError(e);
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapError(Object e) {
    final message = e.toString();
    if (message.contains('401')) {
      return 'Credenciales inválidas';
    }
    if (message.contains('403')) {
      return 'Acceso denegado';
    }
    if (message.contains('404')) {
      return 'Recurso no encontrado';
    }
    return 'Error de conexión o servidor. Intenta nuevamente.';
  }
}


