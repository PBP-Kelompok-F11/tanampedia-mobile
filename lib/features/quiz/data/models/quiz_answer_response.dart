import 'quiz_result.dart';

class QuizAnswerResponse {
  const QuizAnswerResponse({
    required this.result,
    required this.rewardReceived,
    required this.nextReset,
  });

  factory QuizAnswerResponse.fromJson(Map<String, dynamic> json) {
    return QuizAnswerResponse(
      result: QuizResult.fromJson(json['result'] as Map<String, dynamic>),
      rewardReceived: json['reward_received'] as bool,
      nextReset: DateTime.parse(json['next_reset'] as String),
    );
  }

  final QuizResult result;
  final bool rewardReceived;
  final DateTime nextReset;
}
