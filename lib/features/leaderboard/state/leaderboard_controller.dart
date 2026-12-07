import 'package:flutter/foundation.dart';
import 'package:tanampedia/core/network/api_exception.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';
import 'package:tanampedia/features/leaderboard/data/leaderboard_repository.dart';

enum LeaderboardStatus { initial, loading, success, error }

class LeaderboardController extends ChangeNotifier {
  LeaderboardController({LeaderboardRepository? repository})
    : _repository = repository ?? LeaderboardRepository();

  final LeaderboardRepository _repository;
  final List<Profile> ranking = [];
  LeaderboardStatus status = LeaderboardStatus.initial;
  String errorMessage = '';

  Future<void> loadRanking() async {
    status = LeaderboardStatus.loading;
    errorMessage = '';
    notifyListeners();

    try {
      final result = await _repository.getRanking();
      ranking
        ..clear()
        ..addAll(result);
      status = LeaderboardStatus.success;
    } on ApiException catch (error) {
      errorMessage = error.message;
      status = LeaderboardStatus.error;
    } catch (_) {
      errorMessage = 'Terjadi kesalahan tak terduga. Coba lagi.';
      status = LeaderboardStatus.error;
    }
    notifyListeners();
  }
}
