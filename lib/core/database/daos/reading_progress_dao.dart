import 'dart:convert';

import 'package:drift/drift.dart';

import '../../constants/app_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'reading_progress_dao.g.dart';

/// 阅读进度 DAO。
///
/// 每次进度更新都在事务内：写业务表 + 追加 sync_queue。
@DriftAccessor(tables: [ReadingProgress, SyncQueue])
class ReadingProgressDao extends DatabaseAccessor<AppDatabase>
    with _$ReadingProgressDaoMixin {
  ReadingProgressDao(super.db);

  /// 读取某文章的进度。
  Future<ReadingProgressRow?> find(int userId, int articleId) {
    return (select(readingProgress)
          ..where((t) => t.userId.equals(userId) & t.articleId.equals(articleId)))
        .getSingleOrNull();
  }

  /// 监听某文章的进度。
  Stream<ReadingProgressRow?> watch(int userId, int articleId) {
    return (select(readingProgress)
          ..where((t) => t.userId.equals(userId) & t.articleId.equals(articleId)))
        .watchSingleOrNull();
  }

  /// 监听用户的全部进度（统计页用）。
  Stream<List<ReadingProgressRow>> watchAll(int userId) {
    return (select(readingProgress)..where((t) => t.userId.equals(userId)))
        .watch();
  }

  /// 新增或更新进度，并入队同步。
  Future<void> upsertProgress({
    required int userId,
    required int articleId,
    required int lastPosition,
    required double completionRate,
    required int addedReadTime,
    required bool isCompleted,
  }) {
    return transaction(() async {
      final existing = await find(userId, articleId);
      final now = DateTime.now();
      late final int localId;
      late final int newVersion;
      late final String operation;

      if (existing == null) {
        newVersion = 1;
        operation = SyncOperation.insert;
        localId = await into(readingProgress).insert(
          ReadingProgressCompanion.insert(
            userId: userId,
            articleId: articleId,
            lastPosition: Value(lastPosition),
            completionRate: Value(completionRate),
            totalReadTime: Value(addedReadTime),
            isCompleted: Value(isCompleted),
            updatedAt: Value(now),
            version: const Value(1),
          ),
        );
      } else {
        newVersion = existing.version + 1;
        operation = SyncOperation.update;
        localId = existing.id;
        await (update(readingProgress)..where((t) => t.id.equals(localId)))
            .write(
          ReadingProgressCompanion(
            lastPosition: Value(lastPosition),
            completionRate: Value(completionRate),
            totalReadTime: Value(existing.totalReadTime + addedReadTime),
            isCompleted: Value(isCompleted),
            updatedAt: Value(now),
            version: Value(newVersion),
          ),
        );
      }

      final serverId = existing?.serverId;
      final total = (existing?.totalReadTime ?? 0) + addedReadTime;
      await into(syncQueue).insert(
        SyncQueueCompanion.insert(
          targetTable: SyncTables.readingProgress,
          recordId: localId,
          operation: operation,
          payload: jsonEncode({
            'id': serverId,
            'user_id': userId,
            'article_id': articleId,
            'last_position': lastPosition,
            'completion_rate': completionRate,
            'total_read_time': total,
            'is_completed': isCompleted,
            'version': newVersion,
            'updated_at': now.toIso8601String(),
          }),
          version: Value(newVersion),
          updatedAt: Value(now),
        ),
      );
    });
  }
}
