import 'package:json_annotation/json_annotation.dart';

part 'profile.g.dart';

@JsonSerializable()
class Profile {
  const Profile({
    required this.username,
    required this.displayName,
    required this.pediaPoints,
    required this.level,
    this.id,
    this.bio,
    this.profilePictureUrl,
  });

  // Absent from /api/auth/profile/'s own response (present on
  // /api/auth/profiles/ and /api/auth/profiles/<id>/), so this must stay
  // nullable.
  final int? id;
  final String username;

  @JsonKey(name: 'display_name')
  final String displayName;

  final String? bio;

  @JsonKey(name: 'profile_picture_url')
  final String? profilePictureUrl;

  @JsonKey(name: 'pedia_points')
  final int pediaPoints;

  final String level;

  factory Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileToJson(this);
}
