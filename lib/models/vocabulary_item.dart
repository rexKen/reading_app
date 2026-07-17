import 'package:freezed_annotation/freezed_annotation.dart';

part 'vocabulary_item.freezed.dart';
part 'vocabulary_item.g.dart';

/// 生词本条目领域模型。
@freezed
class VocabularyItem with _$VocabularyItem {
  const factory VocabularyItem({
    int? id, // 本地主键
    int? serverId,
    required int userId,
    required String word,
    String? definition,
    String? contextSentence,
    int? articleId,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default(1) int version,
  }) = _VocabularyItem;

  factory VocabularyItem.fromJson(Map<String, dynamic> json) =>
      _$VocabularyItemFromJson(json);
}
