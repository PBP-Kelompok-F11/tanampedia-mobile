String _requiredText(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Invalid $field');
}

class PlantJournal {
  const PlantJournal({
    required this.id,
    required this.userId,
    required this.plantName,
    required this.status,
    required this.isPublic,
    this.thumbnail = '',
    this.startDate,
    this.likesCount = 0,
    this.isLiked = false,
    this.description = '',
    this.growingMedium = '',
    this.location = '',
    this.entryCount,
    this.isOwner = false,
  });

  final String id;
  final int userId;
  final String plantName;
  final String thumbnail;
  final String status;
  final DateTime? startDate;
  final bool isPublic;
  final int likesCount;
  final bool isLiked;

  // Only the journal detail serializer supplies these fields.
  final String description;
  final String growingMedium;
  final String location;
  final int? entryCount;
  final bool isOwner;

  factory PlantJournal.fromJson(Map<String, dynamic> json) {
    if (json['user'] is! int || json['is_public'] is! bool) {
      throw const FormatException('Invalid journal');
    }
    return PlantJournal(
      id: _requiredText(json, 'id'),
      userId: json['user'] as int,
      plantName: _requiredText(json, 'plant_name'),
      thumbnail: json['thumbnail'] as String? ?? '',
      status: _requiredText(json, 'status'),
      startDate: DateTime.tryParse(json['start_date'] as String? ?? ''),
      isPublic: json['is_public'] as bool,
      likesCount: json['likes_count'] as int? ?? 0,
      isLiked: json['is_liked'] == true,
      description: json['description'] as String? ?? '',
      growingMedium: json['growing_medium'] as String? ?? '',
      location: json['location'] as String? ?? '',
      entryCount: json['entry_count'] as int?,
      isOwner: json['is_owner'] == true,
    );
  }

  PlantJournal withLikes(JournalLikes likes) => PlantJournal(
    id: id,
    userId: userId,
    plantName: plantName,
    thumbnail: thumbnail,
    status: status,
    startDate: startDate,
    isPublic: isPublic,
    likesCount: likes.likesCount,
    isLiked: likes.liked,
    description: description,
    growingMedium: growingMedium,
    location: location,
    entryCount: entryCount,
    isOwner: isOwner,
  );
}

class JournalLikes {
  const JournalLikes({required this.liked, required this.likesCount});
  final bool liked;
  final int likesCount;

  factory JournalLikes.fromJson(Map<String, dynamic> json) => JournalLikes(
    liked: json['liked'] as bool,
    likesCount: json['likes_count'] as int,
  );
}

class JournalDraft {
  const JournalDraft({
    required this.plantName,
    this.description = '',
    this.growingMedium = '',
    this.location = '',
    this.status = 'aktif',
    this.isPublic = false,
    this.thumbnail = '',
  });

  final String plantName;
  final String description;
  final String growingMedium;
  final String location;
  final String status;
  final bool isPublic;
  final String thumbnail;

  Map<String, dynamic> toJson() => {
    'plant_name': plantName.trim(),
    'description': description.trim(),
    'growing_medium': growingMedium.trim(),
    'location': location.trim(),
    'status': status,
    'is_public': isPublic,
    'thumbnail': thumbnail.trim(),
  };
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.journalId,
    required this.header,
    required this.content,
    required this.plantCondition,
    this.image = '',
    this.createdAt,
  });

  final String id;
  final String journalId;
  final String header;
  final String content;
  final String image;
  final String plantCondition;
  final DateTime? createdAt;

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: _requiredText(json, 'id'),
    journalId: _requiredText(json, 'journal'),
    header: json['header'] as String? ?? '',
    content: json['content'] as String? ?? '',
    image: json['image'] as String? ?? '',
    plantCondition: _requiredText(json, 'plant_condition'),
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
  );
}

class JournalEntryDraft {
  const JournalEntryDraft({
    required this.header,
    required this.content,
    required this.plantCondition,
    this.image = '',
  });

  final String header;
  final String content;
  final String plantCondition;
  final String image;

  Map<String, dynamic> toJson() => {
    'header': header.trim(),
    'content': content.trim(),
    'plant_condition': plantCondition,
    'image': image.trim(),
  };
}
