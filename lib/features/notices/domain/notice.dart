import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';
part 'notice.g.dart';

enum NoticeCategory { exams, classes, general }

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    @JsonKey(fromJson: _categoryFromJson, toJson: _categoryToJson)
    @Default(NoticeCategory.general)
    NoticeCategory category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') @Default('') String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') @Default('') String bodyBn,
    @JsonKey(
      name: 'published_at',
      fromJson: _dateTimeFromJson,
      toJson: _dateTimeToJson,
    )
    required DateTime publishedAt,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'attachment_label') String? attachmentLabel,
    @JsonKey(name: 'attachment_url') Uri? attachmentUrl,
  }) = _Notice;

  factory Notice.fromJson(Map<String, dynamic> json) =>
      _$NoticeFromJson(json);
}

NoticeCategory _categoryFromJson(Object? value) {
  return switch (value) {
    'exams' => NoticeCategory.exams,
    'classes' => NoticeCategory.classes,
    'general' => NoticeCategory.general,
    _ => NoticeCategory.general,
  };
}

String _categoryToJson(NoticeCategory value) => value.name;

DateTime _dateTimeFromJson(Object? value) {
  if (value is! String) {
    throw const FormatException('published_at must be a string.');
  }
  try {
    return DateTime.parse(value);
  } on FormatException {
    // Supports the time-only format used by the five starter records.
    final parts = value.split(':');
    if (parts.length < 2 || parts.length > 3) rethrow;
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
      parts.length == 3 ? int.parse(parts[2]) : 0,
    );
  }
}

String _dateTimeToJson(DateTime value) => value.toIso8601String();
