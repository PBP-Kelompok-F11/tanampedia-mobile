import 'package:json_annotation/json_annotation.dart';

part 'profile.g.dart';

@JsonSerializable()
class Profile {
  const Profile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.pediaPoints,
    required this.level,
    this.bio,
    this.profilePictureUrl,
  });

  final int id;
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
