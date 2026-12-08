import 'package:flutter_test/flutter_test.dart';
import 'package:tanampedia/features/quiz/data/models/quiz_answer_response.dart';
import 'package:tanampedia/features/quiz/data/models/quiz_today_response.dart';

Map<String, dynamic> optionJson({
  required int id,
  required int position,
  required String text,
  bool? isCorrect,
}) {
  final json = <String, dynamic>{
    'id': id,
    'position': position,
    'text': text,
  };
  if (isCorrect != null) json['is_correct'] = isCorrect;
  return json;
}

Map<String, dynamic> resultJson({
  required bool isCorrect,
  required int pointsAwarded,
}) {
  return {
    'question_id': 10,
    'prompt': 'Apa fungsi kompos?',
    'explanation': 'Kompos menambah bahan organik pada tanah.',
    'options': [
      optionJson(id: 1, position: 1, text: 'Menyuburkan tanah', isCorrect: true),
      optionJson(id: 2, position: 2, text: 'Mengurangi air', isCorrect: false),
    ],
    'selected_option': 1,
    'is_correct': isCorrect,
    'points_awarded': pointsAwarded,
  };
}

Map<String, dynamic> statusJson({required bool answered, required bool correct}) {
  return {
    'answered': answered,
    'answered_correctly': correct,
    'next_reset': '2026-12-09',
    'reward_points': 10,
  };
}

void main() {
  test('parses an active quiz question and answer token', () {
    final response = QuizTodayResponse.fromJson({
      'status': statusJson(answered: false, correct: false),
      'question': {
        'question_id': 10,
        'prompt': 'Apa fungsi kompos?',
        'options': [
          optionJson(id: 1, position: 1, text: 'Menyuburkan tanah'),
          optionJson(id: 2, position: 2, text: 'Mengurangi air'),
        ],
      },
      'answer_token': 'token-123',
      'result': null,
    });

    expect(response.question?.questionId, 10);
    expect(response.question?.options.first.label, 'A');
    expect(response.answerToken, 'token-123');
    expect(response.result, isNull);
  });

  test('parses a correct result and cooldown status', () {
    final response = QuizTodayResponse.fromJson({
      'status': statusJson(answered: true, correct: true),
      'question': null,
      'answer_token': null,
      'result': resultJson(isCorrect: true, pointsAwarded: 10),
    });

    expect(response.status.answeredCorrectly, isTrue);
    expect(response.result?.isCorrect, isTrue);
    expect(response.result?.pointsAwarded, 10);
    expect(response.status.nextReset, DateTime(2026, 12, 9));
  });

  test('parses an incorrect answer response', () {
    final response = QuizAnswerResponse.fromJson({
      'result': resultJson(isCorrect: false, pointsAwarded: 0),
      'reward_received': false,
      'next_reset': '2026-12-09',
    });

    expect(response.result.isCorrect, isFalse);
    expect(response.result.pointsAwarded, 0);
    expect(response.rewardReceived, isFalse);
  });

  test('parses an empty quiz response', () {
    final response = QuizTodayResponse.fromJson({
      'status': statusJson(answered: false, correct: false),
      'question': null,
      'answer_token': null,
      'result': null,
    });

    expect(response.question, isNull);
    expect(response.answerToken, isNull);
    expect(response.result, isNull);
  });
}
