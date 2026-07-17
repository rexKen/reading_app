import 'package:freezed_annotation/freezed_annotation.dart';

part 'reading_progress.freezed.dart';
part 'reading_progress.g.dart';

/// 阅读进度领域模型。
@freezed
class ReadingProgressEntity with _$ReadingProgressEntity {
  const factory ReadingProgressEntity({
    int? id, // 本地主键
    int? serverId,
    required int userId,
    required int articleId,
    @Default(0) int lastPosition,
    @Default(0) double completionRate,
    @Default(0) int totalReadTime,
    @Default(false) bool isCompleted,
    DateTime? updatedAt,
    @Default(1) int version,
  }) = _ReadingProgressEntity;

  factory ReadingProgressEntity.fromJson(Map<String, dynamic> json) =>
      _$ReadingProgressEntityFromJson(json);
}
