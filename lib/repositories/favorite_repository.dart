import 'dart:async';

import '../core/database/app_database.dart';
import '../core/database/daos/favorite_dao.dart';
import '../models/favorite.dart';

/// 收藏仓储。
class FavoriteRepository {
  FavoriteRepository({required FavoriteDao dao}) : _dao = dao;

  final FavoriteDao _dao;

  Stream<List<Favorite>> watchAll(int userId) {
    return _dao.watchAll(userId).map(
          (rows) => rows.map(_toEntity).toList(growable: false),
        );
  }

  Stream<bool> watchIsFavorite(int userId, int articleId) {
    return _dao.watchIsFavorite(userId, articleId);
  }

  /// 切换收藏，返回切换后的状态（true=已收藏）。
  Future<bool> toggle(int userId, int articleId) {
    return _dao.toggle(userId, articleId);
  }

  Favorite _toEntity(FavoriteRow r) {
    return Favorite(
      id: r.id,
      serverId: r.serverId,
      userId: r.userId,
      articleId: r.articleId,
      createdAt: r.createdAt,
      version: r.version,
    );
  }
}
