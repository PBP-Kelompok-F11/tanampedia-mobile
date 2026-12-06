import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tanampedia/core/network/api_exception.dart';
import 'package:tanampedia/features/auth/data/auth_repository.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthController extends ChangeNotifier {
  AuthController({AuthRepository? repository}) : _repository = repository ?? AuthRepository();

  static const _tokenKey = 'auth_token';

  final AuthRepository _repository;

  AuthStatus status = AuthStatus.unknown;
  Profile? profile;
  String? token;
  bool isSubmitting = false;
  String errorMessage = '';
  Map<String, List<String>>? fieldErrors;

  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    if (savedToken == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      profile = await _repository.getProfile(savedToken);
      token = savedToken;
      status = AuthStatus.authenticated;
    } catch (_) {
      await prefs.remove(_tokenKey);
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> register({
    required String username,
    required String password1,
    required String password2,
    required String displayName,
  }) {
    return _submit(
      () => _repository.register(
        username: username,
        password1: password1,
        password2: password2,
        displayName: displayName,
      ),
    );
  }

  Future<bool> login({required String username, required String password}) {
    return _submit(() => _repository.login(username: username, password: password));
  }

  Future<bool> _submit(Future<String> Function() action) async {
    isSubmitting = true;
    errorMessage = '';
    fieldErrors = null;
    notifyListeners();

    try {
      final newToken = await action();
      profile = await _repository.getProfile(newToken);
      token = newToken;
      status = AuthStatus.authenticated;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, newToken);
      return true;
    } on ApiException catch (error) {
      errorMessage = error.message;
      fieldErrors = error.fieldErrors;
      return false;
    } catch (_) {
      errorMessage = 'Terjadi kesalahan tak terduga. Coba lagi.';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String displayName,
    required String bio,
    required String profilePictureUrl,
  }) async {
    final currentToken = token;
    final currentId = profile?.id;
    if (currentToken == null || currentId == null) {
      errorMessage = 'Sesi tidak valid. Silakan login kembali.';
      notifyListeners();
      return false;
    }

    isSubmitting = true;
    errorMessage = '';
    fieldErrors = null;
    notifyListeners();

    try {
      profile = await _repository.updateProfile(
        id: currentId,
        token: currentToken,
        displayName: displayName,
        bio: bio,
        profilePictureUrl: profilePictureUrl,
      );
      return true;
    } on ApiException catch (error) {
      errorMessage = error.message;
      fieldErrors = error.fieldErrors;
      return false;
    } catch (_) {
      errorMessage = 'Terjadi kesalahan tak terduga. Coba lagi.';
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (errorMessage.isEmpty && fieldErrors == null) {
      return;
    }
    errorMessage = '';
    fieldErrors = null;
    notifyListeners();
  }

  Future<void> logout() async {
    final currentToken = token;
    if (currentToken != null) {
      try {
        await _repository.logout(currentToken);
      } catch (_) {
        // Clear the local session regardless so the user is never stuck logged in.
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    token = null;
    profile = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
