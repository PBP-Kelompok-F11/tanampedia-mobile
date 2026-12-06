abstract final class ApiConstants {
  // Mobile mengambil data melalui Django REST Framework.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String catalogPlantsPath = '/api/catalog/plants/';

  static String catalogPlantDetailPath(String slug) {
    return '$catalogPlantsPath$slug/';
  }

  static const String authRegisterPath = '/api/auth/register/';
  static const String authLoginPath = '/api/auth/login/';
  static const String authLogoutPath = '/api/auth/logout/';
  static const String authProfilePath = '/api/auth/profile/';
  static const String authProfilesPath = '/api/auth/profiles/';

  static String authProfileDetailPath(int id) {
    return '$authProfilesPath$id/';
  }
}
