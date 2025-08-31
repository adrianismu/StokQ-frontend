import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_service.dart';
import '../models/user.dart';
import '../models/api_response.dart';
import '../utils/constants.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  AuthState _state = AuthState.initial;
  User? _user;
  String _errorMessage = '';
  bool _isLoading = false;

  // Getters
  AuthState get state => _state;
  User? get user => _user;
  String get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _state == AuthState.authenticated;

  AuthProvider() {
    _checkAuthStatus();
  }

  // Check if user is already logged in
  Future<void> _checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;
      final token = prefs.getString(AppConstants.tokenKey);
      
      if (isLoggedIn && token != null && token.isNotEmpty) {
        // Try to get user data from storage
        final userData = prefs.getString(AppConstants.userKey);
        if (userData != null) {
          // Parse user data (this is simplified, in real app you might want to validate token)
          _state = AuthState.authenticated;
          notifyListeners();
        } else {
          await logout();
        }
      } else {
        _state = AuthState.unauthenticated;
        notifyListeners();
      }
    } catch (e) {
      _state = AuthState.unauthenticated;
      notifyListeners();
    }
  }

  // Register new user
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = RegisterRequest(
        name: name,
        email: email,
        password: password,
      );

      final response = await _apiService.register(request);

      if (response.success && response.data != null) {
        _user = response.data!.user;
        _state = AuthState.authenticated;
        notifyListeners();
      } else {
        _setError(response.error ?? 'Registration failed');
      }
    } catch (e) {
      _setError('An unexpected error occurred during registration');
    } finally {
      _setLoading(false);
    }
  }

  // Login user
  Future<void> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = LoginRequest(
        email: email,
        password: password,
      );

      final response = await _apiService.login(request);

      if (response.success && response.data != null) {
        _user = response.data!.user;
        _state = AuthState.authenticated;
        notifyListeners();
      } else {
        _setError(response.error ?? 'Login failed');
      }
    } catch (e) {
      _setError('An unexpected error occurred during login');
    } finally {
      _setLoading(false);
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.userKey);
      await prefs.setBool(AppConstants.isLoggedInKey, false);
      
      _user = null;
      _state = AuthState.unauthenticated;
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('Error during logout');
    }
  }

  // Get current user data
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(AppConstants.userKey);
      if (userData != null) {
        // In a real app, you would properly parse JSON here
        // For now, return the current user
        return _user;
      }
    } catch (e) {
      debugPrint('Error getting current user: $e');
    }
    return null;
  }

  // Check if token exists
  Future<bool> hasToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.tokenKey);
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _state = AuthState.error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = '';
    if (_state == AuthState.error) {
      _state = _user != null ? AuthState.authenticated : AuthState.unauthenticated;
    }
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
