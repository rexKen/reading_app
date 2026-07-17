import 'dart:async';

import '../core/database/app_database.dart';
import '../core/database/daos/vocabulary_dao.dart';
import '../models/vocabulary_item.dart';

/// 生词本仓储。
class VocabularyRepository {
  VocabularyRepository({required VocabularyDao dao}) : _dao = dao;

  final VocabularyDao _dao;

  Stream<List<VocabularyItem>> watchAll(int userId) {
    return _dao.watchAll(userId).map(
          (rows) => rows.map(_toEntity).toList(growable: false),
        );
  }

  Future<bool> exists(int userId, String word) => _dao.exists(userId, word);

  Future<int> addWord({
    required int userId,
    required String word,
    String? definition,
    String? contextSentence,
    int? articleId,
  }) {
    return _dao.addWord(
      userId: userId,
      word: word,
      definition: definition,
      contextSentence: contextSentence,
      articleId: articleId,
    );
  }

  Future<void> removeWord(int localId) => _dao.removeWord(localId);

  VocabularyItem _toEntity(VocabularyRow r) {
    return VocabularyItem(
      id: r.id,
      serverId: r.serverId,
      userId: r.userId,
      word: r.word,
      definition: r.definition,
      contextSentence: r.contextSentence,
      articleId: r.articleId,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      version: r.version,
    );
  }
}
