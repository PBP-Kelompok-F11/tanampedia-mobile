import 'package:tanampedia/core/network/api_exception.dart';
import 'package:tanampedia/features/auth/data/auth_api.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';

class AuthRepository {
  AuthRepository({AuthApi? api}) : _api = api ?? AuthApi();

  final AuthApi _api;

  Future<String> register({
    required String username,
    required String password1,
    required String password2,
    required String displayName,
  }) async {
    final json = await _api.register(
      username: username,
      password1: password1,
      password2: password2,
      displayName: displayName,
    );
    return _extractToken(json);
  }

  Future<String> login({required String username, required String password}) async {
    final json = await _api.login(username: username, password: password);
    return _extractToken(json);
  }

  Future<void> logout(String token) {
    return _api.logout(token);
  }

  Future<Profile> getProfile(String token) async {
    final json = await _api.getProfile(token);
    return Profile.fromJson(json);
  }

  Future<Profile> updateProfile({
    required int id,
    required String token,
    required String displayName,
    required String bio,
    required String profilePictureUrl,
  }) async {
    final json = await _api.updateProfile(
      id: id,
      token: token,
      body: {
        'display_name': displayName,
        'bio': bio,
        'profile_picture_url': profilePictureUrl,
      },
    );
    return Profile.fromJson(json);
  }

  String _extractToken(Map<String, dynamic> json) {
    final token = json['token'];
    if (token is String && token.isNotEmpty) {
      return token;
    }
    throw const ApiException(message: 'Token tidak ditemukan pada respons server.');
  }
}
