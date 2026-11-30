// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Author _$AuthorFromJson(Map<String, dynamic> json) => Author(
  username: json['username'] as String,
  name: json['name'] as String,
  id: (json['id'] as num?)?.toInt(),
);

Map<String, dynamic> _$AuthorToJson(Author instance) => <String, dynamic>{
  'username': instance.username,
  'name': instance.name,
};

Question _$QuestionFromJson(Map<String, dynamic> json) => Question(
  author: Author.fromJson(json['author'] as Map<String, dynamic>),
  title: json['title'] as String,
  content: json['content'] as String,
  isAuthor: json['is_author'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  id: (json['id'] as num?)?.toInt(),
);

Map<String, dynamic> _$QuestionToJson(Question instance) => <String, dynamic>{
  'title': instance.title,
  'content': instance.content,
  'author': instance.author,
  'is_author': instance.isAuthor,
  'created_at': instance.createdAt.toIso8601String(),
};

Answer _$AnswerFromJson(Map<String, dynamic> json) => Answer(
  question: Question.fromJson(json['question'] as Map<String, dynamic>),
  author: Author.fromJson(json['author'] as Map<String, dynamic>),
  content: json['content'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  isAuthor: json['is_author'] as bool,
  upvoteCount: (json['upvote_count'] as num).toInt(),
  isUpvoted: json['is_upvoted'] as bool,
  upvotedByNames: json['upvoted_by_names'] as String,
  id: (json['id'] as num?)?.toInt(),
);

Map<String, dynamic> _$AnswerToJson(Answer instance) => <String, dynamic>{
  'content': instance.content,
  'author': instance.author,
  'is_author': instance.isAuthor,
  'created_at': instance.createdAt.toIso8601String(),
  'is_upvoted': instance.isUpvoted,
  'upvoted_by_names': instance.upvotedByNames,
  'upvote_count': instance.upvoteCount,
  'question': instance.question,
};
