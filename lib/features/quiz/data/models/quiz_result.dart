import 'quiz_option.dart';

class QuizResult {
  const QuizResult({
    required this.questionId,
    required this.prompt,
    required this.explanation,
    required this.options,
    required this.selectedOption,
    required this.isCorrect,
    required this.pointsAwarded,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      questionId: json['question_id'] as int,
      prompt: json['prompt'] as String,
      explanation: json['explanation'] as String,
      options: (json['options'] as List<dynamic>)
          .map((item) => QuizOption.fromJson(item as Map<String, dynamic>))
          .toList(),
      selectedOption: json['selected_option'] as int?,
      isCorrect: json['is_correct'] as bool,
      pointsAwarded: json['points_awarded'] as int,
    );
  }

  final int questionId;
  final String prompt;
  final String explanation;
  final List<QuizOption> options;
  final int? selectedOption;
  final bool isCorrect;
  final int pointsAwarded;
}
