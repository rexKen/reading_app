import 'package:freezed_annotation/freezed_annotation.dart';

part 'favorite.freezed.dart';
part 'favorite.g.dart';

/// 收藏文章领域模型。
@freezed
class Favorite with _$Favorite {
  const factory Favorite({
    int? id, // 本地主键
    int? serverId,
    required int userId,
    required int articleId,
    DateTime? createdAt,
    @Default(1) int version,
  }) = _Favorite;

  factory Favorite.fromJson(Map<String, dynamic> json) =>
      _$FavoriteFromJson(json);
}
