class ApiConstants {
  ApiConstants._();

  /// Default API Base URL (Android Emulator localhost mapping)
  static String baseUrl = 'http://10.0.2.2:8000/api';

  // Auth Endpoints
  static const String login = '/auth/login/';
  static const String refreshToken = '/auth/refresh/';
  static const String logout = '/auth/logout/';

  // Account Endpoints
  static const String profile = '/account/me/';
  static const String changePassword = '/account/password/';

  // Barista Management Endpoints (Supervisor Only)
  static const String users = '/users/';
  static String userDetail(int id) => '/users/$id/';

  // Platform Administration Endpoints (Platform Admin Only)
  static const String platformUsers = '/platform/users/';
  static String platformUserDetail(int id) => '/platform/users/$id/';
  static const String platformSupervisors = '/platform/supervisors/';
  static String platformSupervisorDetail(int id) => '/platform/supervisors/$id/';
  static const String platformCafes = '/platform/cafes/';
  static String platformCafeDetail(int id) => '/platform/cafes/$id/';
}
