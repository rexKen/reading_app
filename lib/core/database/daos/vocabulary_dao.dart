import 'dart:convert';

import 'package:drift/drift.dart';

import '../../constants/app_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'vocabulary_dao.g.dart';

/// 生词本 DAO。写操作入队同步。
@DriftAccessor(tables: [Vocabulary, SyncQueue])
class VocabularyDao extends DatabaseAccessor<AppDatabase>
    with _$VocabularyDaoMixin {
  VocabularyDao(super.db);

  /// 监听用户的生词列表（按创建时间倒序）。
  Stream<List<VocabularyRow>> watchAll(int userId) {
    return (select(vocabulary)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// 判断单词是否已收藏。
  Future<bool> exists(int userId, String word) async {
    final row = await (select(vocabulary)
          ..where((t) => t.userId.equals(userId) & t.word.equals(word)))
        .getSingleOrNull();
    return row != null;
  }

  /// 添加生词，并入队同步。
  Future<int> addWord({
    required int userId,
    required String word,
    String? definition,
    String? contextSentence,
    int? articleId,
  }) {
    return transaction(() async {
      final now = DateTime.now();
      final localId = await into(vocabulary).insert(
        VocabularyCompanion.insert(
          userId: userId,
          word: word,
          definition: Value(definition),
          contextSentence: Value(contextSentence),
          articleId: Value(articleId),
          createdAt: Value(now),
          updatedAt: Value(now),
          version: const Value(1),
        ),
      );
      await into(syncQueue).insert(
        SyncQueueCompanion.insert(
          targetTable: SyncTables.vocabulary,
          recordId: localId,
          operation: SyncOperation.insert,
          payload: jsonEncode({
            'id': null,
            'user_id': userId,
            'word': word,
            'definition': definition,
            'context_sentence': contextSentence,
            'article_id': articleId,
            'version': 1,
            'updated_at': now.toIso8601String(),
          }),
          version: const Value(1),
          updatedAt: Value(now),
        ),
      );
      return localId;
    });
  }

  /// 删除生词，并入队 delete。
  Future<void> removeWord(int localId) {
    return transaction(() async {
      final row = await (select(vocabulary)..where((t) => t.id.equals(localId)))
          .getSingleOrNull();
      if (row == null) return;
      await (delete(vocabulary)..where((t) => t.id.equals(localId))).go();
      final now = DateTime.now();
      await into(syncQueue).insert(
        SyncQueueCompanion.insert(
          targetTable: SyncTables.vocabulary,
          recordId: localId,
          operation: SyncOperation.delete,
          payload: jsonEncode({
            'id': row.serverId,
            'version': row.version,
            'updated_at': now.toIso8601String(),
          }),
          version: Value(row.version),
          updatedAt: Value(now),
        ),
      );
    });
  }
}
