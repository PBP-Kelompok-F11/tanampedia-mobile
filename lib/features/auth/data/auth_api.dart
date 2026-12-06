import 'package:tanampedia/core/constants/api_constants.dart';
import 'package:tanampedia/core/network/api_client.dart';

class AuthApi {
  AuthApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> register({
    required String username,
    required String password1,
    required String password2,
    required String displayName,
  }) {
    return _client.postJson(
      ApiConstants.authRegisterPath,
      body: {
        'username': username,
        'password1': password1,
        'password2': password2,
        'display_name': displayName,
      },
    );
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) {
    return _client.postJson(
      ApiConstants.authLoginPath,
      body: {'username': username, 'password': password},
    );
  }

  Future<Map<String, dynamic>> logout(String token) {
    return _client.postJson(ApiConstants.authLogoutPath, token: token);
  }

  Future<Map<String, dynamic>> getProfile(String token) {
    return _client.getJson(ApiConstants.authProfilePath, token: token);
  }

  Future<Map<String, dynamic>> updateProfile({
    required int id,
    required String token,
    required Map<String, dynamic> body,
  }) {
    return _client.patchJson(
      ApiConstants.authProfileDetailPath(id),
      body: body,
      token: token,
    );
  }
}
