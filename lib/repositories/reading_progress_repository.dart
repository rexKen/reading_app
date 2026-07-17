import 'dart:async';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/reading_progress_dao.dart';
import '../../../models/reading_progress.dart';

/// 阅读进度仓储：包装 DAO，对外暴露领域模型 + 流。
class ReadingProgressRepository {
  ReadingProgressRepository({required ReadingProgressDao dao}) : _dao = dao;

  final ReadingProgressDao _dao;

  /// 监听某用户的全部进度（统计页用）。
  Stream<List<ReadingProgressEntity>> watchAll(int userId) {
    return _dao.watchAll(userId).map(
          (rows) => rows.map(_toEntity).toList(growable: false),
        );
  }

  /// 监听单篇进度。
  Stream<ReadingProgressEntity?> watchOne(int userId, int articleId) {
    return _dao.watch(userId, articleId).map((r) => r == null ? null : _toEntity(r));
  }

  /// 更新进度（事务内：写业务表 + 入队同步）。
  Future<void> saveProgress({
    required int userId,
    required int articleId,
    required int lastPosition,
    required double completionRate,
    required int addedReadTime,
    required bool isCompleted,
  }) {
    return _dao.upsertProgress(
      userId: userId,
      articleId: articleId,
      lastPosition: lastPosition,
      completionRate: completionRate,
      addedReadTime: addedReadTime,
      isCompleted: isCompleted,
    );
  }

  ReadingProgressEntity _toEntity(ReadingProgressRow r) {
    return ReadingProgressEntity(
      id: r.id,
      serverId: r.serverId,
      userId: r.userId,
      articleId: r.articleId,
      lastPosition: r.lastPosition,
      completionRate: r.completionRate,
      totalReadTime: r.totalReadTime,
      isCompleted: r.isCompleted,
      updatedAt: r.updatedAt,
      version: r.version,
    );
  }
}
