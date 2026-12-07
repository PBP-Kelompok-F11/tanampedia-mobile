import 'quiz_question.dart';
import 'quiz_result.dart';
import 'quiz_status.dart';

class QuizTodayResponse {
  const QuizTodayResponse({
    required this.status,
    required this.question,
    required this.answerToken,
    required this.result,
  });

  factory QuizTodayResponse.fromJson(Map<String, dynamic> json) {
    final questionJson = json['question'];
    final resultJson = json['result'];
    return QuizTodayResponse(
      status: QuizStatus.fromJson(json['status'] as Map<String, dynamic>),
      question: questionJson is Map<String, dynamic>
          ? QuizQuestion.fromJson(questionJson)
          : null,
      answerToken: json['answer_token'] as String?,
      result: resultJson is Map<String, dynamic>
          ? QuizResult.fromJson(resultJson)
          : null,
    );
  }

  final QuizStatus status;
  final QuizQuestion? question;
  final String? answerToken;
  final QuizResult? result;
}
