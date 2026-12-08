class QuizStatus {
  const QuizStatus({
    required this.answered,
    required this.answeredCorrectly,
    required this.nextReset,
    required this.rewardPoints,
  });

  factory QuizStatus.fromJson(Map<String, dynamic> json) {
    return QuizStatus(
      answered: json['answered'] as bool,
      answeredCorrectly: json['answered_correctly'] as bool,
      nextReset: DateTime.parse(json['next_reset'] as String),
      rewardPoints: json['reward_points'] as int,
    );
  }

  final bool answered;
  final bool answeredCorrectly;
  final DateTime nextReset;
  final int rewardPoints;
}
