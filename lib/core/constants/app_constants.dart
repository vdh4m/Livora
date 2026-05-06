class AppConstants {
  AppConstants._();

  static const String baseUrl    = 'https://api.livora.app/v1';
  static const String tokenKey   = 'livora_auth_token';
  static const String userKey    = 'livora_cached_user';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
