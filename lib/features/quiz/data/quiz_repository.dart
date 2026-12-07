import 'quiz_api.dart';
import 'models/quiz_answer_response.dart';
import 'models/quiz_today_response.dart';

class QuizRepository {
  QuizRepository({QuizApi? api}) : _api = api ?? QuizApi();

  final QuizApi _api;

  Future<QuizTodayResponse> getTodayQuiz(String token) => _api.getTodayQuiz(token);

  Future<QuizAnswerResponse> submitAnswer({
    required String token,
    required String answerToken,
    required int optionId,
  }) {
    return _api.submitAnswer(
      token: token,
      answerToken: answerToken,
      optionId: optionId,
    );
  }

  void close() => _api.close();
}
