import 'dart:convert';

import 'package:drift/drift.dart';

import '../../constants/app_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'favorite_dao.g.dart';

/// 收藏 DAO。写操作入队同步。
@DriftAccessor(tables: [Favorites, SyncQueue])
class FavoriteDao extends DatabaseAccessor<AppDatabase>
    with _$FavoriteDaoMixin {
  FavoriteDao(super.db);

  /// 监听用户收藏列表。
  Stream<List<FavoriteRow>> watchAll(int userId) {
    return (select(favorites)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// 监听某文章是否已收藏。
  Stream<bool> watchIsFavorite(int userId, int articleId) {
    return (select(favorites)
          ..where((t) => t.userId.equals(userId) & t.articleId.equals(articleId)))
        .watchSingleOrNull()
        .map((row) => row != null);
  }

  Future<FavoriteRow?> _find(int userId, int articleId) {
    return (select(favorites)
          ..where((t) => t.userId.equals(userId) & t.articleId.equals(articleId)))
        .getSingleOrNull();
  }

  /// 切换收藏状态，并入队同步。返回切换后的状态（true=已收藏）。
  Future<bool> toggle(int userId, int articleId) {
    return transaction(() async {
      final existing = await _find(userId, articleId);
      final now = DateTime.now();
      if (existing == null) {
        final localId = await into(favorites).insert(
          FavoritesCompanion.insert(
            userId: userId,
            articleId: articleId,
            createdAt: Value(now),
            version: const Value(1),
          ),
        );
        await into(syncQueue).insert(
          SyncQueueCompanion.insert(
            targetTable: SyncTables.favorites,
            recordId: localId,
            operation: SyncOperation.insert,
            payload: jsonEncode({
              'id': null,
              'user_id': userId,
              'article_id': articleId,
              'version': 1,
              'updated_at': now.toIso8601String(),
            }),
            version: const Value(1),
            updatedAt: Value(now),
          ),
        );
        return true;
      } else {
        await (delete(favorites)..where((t) => t.id.equals(existing.id))).go();
        await into(syncQueue).insert(
          SyncQueueCompanion.insert(
            targetTable: SyncTables.favorites,
            recordId: existing.id,
            operation: SyncOperation.delete,
            payload: jsonEncode({
              'id': existing.serverId,
              'version': existing.version,
              'updated_at': now.toIso8601String(),
            }),
            version: Value(existing.version),
            updatedAt: Value(now),
          ),
        );
        return false;
      }
    });
  }
}
