import 'package:tanampedia/core/constants/api_constants.dart';
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';

class LeaderboardApi {
  LeaderboardApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Profile>> getProfiles() async {
    final json = await _client.getJsonList(ApiConstants.authProfilesPath);
    return json
        .whereType<Map<String, dynamic>>()
        .map(Profile.fromJson)
        .toList();
  }
}
