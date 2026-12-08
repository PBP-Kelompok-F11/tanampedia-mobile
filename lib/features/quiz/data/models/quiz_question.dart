import 'quiz_option.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.questionId,
    required this.prompt,
    required this.options,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      questionId: json['question_id'] as int,
      prompt: json['prompt'] as String,
      options: (json['options'] as List<dynamic>)
          .map((item) => QuizOption.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int questionId;
  final String prompt;
  final List<QuizOption> options;
}
