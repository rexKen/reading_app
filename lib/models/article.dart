import 'package:freezed_annotation/freezed_annotation.dart';

part 'article.freezed.dart';
part 'article.g.dart';

/// 文章领域模型。
///
/// [isDownloaded] 为本地字段，服务端不返回，默认为 false。
@freezed
class Article with _$Article {
  const factory Article({
    required int id,
    required String title,
    @Default('') String content,
    @Default('daily') String category,
    @Default('beginner') String difficulty,
    @Default(0) int wordCount,
    @Default(true) bool isPublished,
    @Default(false) bool isDownloaded,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default(1) int version,
  }) = _Article;

  factory Article.fromJson(Map<String, dynamic> json) =>
      _$ArticleFromJson(json);
}
