class QuizOption {
  const QuizOption({
    required this.id,
    required this.position,
    required this.text,
    this.isCorrect,
  });

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: json['id'] as int,
      position: json['position'] as int,
      text: json['text'] as String,
      isCorrect: json['is_correct'] as bool?,
    );
  }

  final int id;
  final int position;
  final String text;
  final bool? isCorrect;

  String get label => String.fromCharCode(64 + position);
}
