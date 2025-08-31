class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://localhost:8080/api/v1';
  static const String apiTimeout = '30'; // seconds
  
  // SharedPreferences Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String isLoggedInKey = 'is_logged_in';
  
  // App Information
  static const String appName = 'StokQ';
  static const String appVersion = '1.0.0';
  
  // Default Values
  static const int defaultStock = 0;
  static const double defaultPrice = 0.0;
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxSkuLength = 20;
  static const int maxProductNameLength = 100;
}
