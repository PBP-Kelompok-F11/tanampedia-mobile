import 'package:json_annotation/json_annotation.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';

part 'model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Question {
  const Question({
    required this.author,
    required this.title,
    required this.content,
    required this.isAuthor,
    required this.createdAt,
    this.id,
  });

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;
  final String title;
  final String content;
  final Profile author;
  final bool isAuthor;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => _$QuestionToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Answer {
  const Answer({
    required this.question,
    required this.author,
    required this.content,
    required this.createdAt,
    required this.isAuthor,
    required this.upvoteCount,
    required this.isUpvoted,
    required this.upvotedByNames,
    this.id,
  });

  factory Answer.fromJson(Map<String, dynamic> json) => _$AnswerFromJson(json);

  @JsonKey(includeToJson: false)
  final int? id;
  final String content;
  final Profile author;
  final bool isAuthor;
  final DateTime createdAt;
  final bool isUpvoted;
  final String upvotedByNames;
  final int upvoteCount;
  final Question question;

  Map<String, dynamic> toJson() => _$AnswerToJson(this);
}
