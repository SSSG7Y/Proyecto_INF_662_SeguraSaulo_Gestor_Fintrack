import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  AuthProvider(this._apiService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final receivedToken = await _apiService.login(email, password);
      _token = receivedToken;
      _apiService.setToken(receivedToken);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'No se pudo conectar con el servidor: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.logout();
    } catch (_) {
      // Si el token ya expiró o no hay red, limpiamos el estado local igual
    } finally {
      _token = null;
      _apiService.setToken(null);
      await _dbHelper.clearAll();
      _isLoading = false;
      notifyListeners();
    }
  }
}