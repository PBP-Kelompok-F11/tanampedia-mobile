import 'package:tanampedia/features/auth/data/models/profile.dart';
import 'package:tanampedia/features/leaderboard/data/leaderboard_api.dart';

class LeaderboardRepository {
  LeaderboardRepository({LeaderboardApi? api}) : _api = api ?? LeaderboardApi();

  final LeaderboardApi _api;

  Future<List<Profile>> getRanking() async {
    final profiles = await _api.getProfiles();
    profiles.sort((a, b) {
      final pointsCompare = b.pediaPoints.compareTo(a.pediaPoints);
      if (pointsCompare != 0) return pointsCompare;
      return a.username.compareTo(b.username);
    });
    return profiles;
  }
}
