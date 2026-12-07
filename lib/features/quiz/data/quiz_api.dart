import 'package:tanampedia/core/constants/api_constants.dart';
import 'package:tanampedia/core/network/api_client.dart';

import 'models/quiz_answer_response.dart';
import 'models/quiz_today_response.dart';

class QuizApi {
  QuizApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<QuizTodayResponse> getTodayQuiz(String token) async {
    final json = await _client.getJson(ApiConstants.quizTodayPath, token: token);
    return QuizTodayResponse.fromJson(json);
  }

  Future<QuizAnswerResponse> submitAnswer({
    required String token,
    required String answerToken,
    required int optionId,
  }) async {
    final json = await _client.postJson(
      ApiConstants.quizAnswerPath,
      token: token,
      body: {'answer_token': answerToken, 'option': optionId},
    );
    return QuizAnswerResponse.fromJson(json);
  }

  void close() => _client.close();
}
