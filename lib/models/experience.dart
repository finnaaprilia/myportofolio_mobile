import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Portfolio project synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    // required parameters for description, category
    required this.description,
    required this.category,
    // Add optional parameter thumbnail (default '') and nullable startedAt, endedAt, id
    this.thumbnail = '',
    this.startedAt,
    this.endedAt,
    this.id,
  });

  // Implement factory Experience.fromJson(Map<String, dynamic> json)
  // delegating to _$ExperienceFromJson(json)
  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  // auto_now_add di Django: diisi server, jadi tidak dikirim saat POST
  @JsonKey(includeToJson: false)
  final DateTime? startedAt;

  final DateTime? endedAt;

  // Implement Map<String, dynamic> toJson() delegating to _$ExperienceToJson(this)
  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
