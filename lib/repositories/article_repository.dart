import 'dart:async';

import 'package:drift/drift.dart' show Value;

import '../core/constants/app_constants.dart';
import '../core/database/app_database.dart';
import '../core/database/daos/article_dao.dart';
import '../core/network/api_service.dart';
import '../models/article.dart';

/// 文章仓储：拉取远端 → 缓存到 Drift；本地是 UI 的唯一数据源。
///
/// 设计点：
/// - 列表 UI 只读 `watchArticles` 流（来自 [ArticleDao]），从不直接读 API。
/// - `fetchAndCacheArticles` 拉远端并写入本地；下拉刷新、登录后会自动触发。
/// - 文章是服务端只读内容，写操作（仅 `markDownloaded`）不入同步队列。
class ArticleRepository {
  ArticleRepository({required ApiService api, required ArticleDao dao})
      : _api = api,
        _dao = dao;

  final ApiService _api;
  final ArticleDao _dao;

  /// 监听已下载文章列表（离线下也能用）。
  Stream<List<ArticleRow>> watchArticles({
    String? category,
    String? difficulty,
    String? keyword,
    bool onlyDownloaded = true,
  }) {
    return _dao.watchArticles(
      category: category,
      difficulty: difficulty,
      keyword: keyword,
      onlyDownloaded: onlyDownloaded,
    );
  }

  /// 监听单篇文章。
  Stream<ArticleRow?> watchArticle(int id) => _dao.watchById(id);

  /// 拉取服务端文章列表并写入本地缓存。
  /// 返回 (拉到的条数, 服务端总数, 是否还有下一页)。
  Future<({int count, int total, bool hasMore})> fetchAndCacheArticles({
    String? category,
    String? difficulty,
    String? search,
    int page = 1,
    int pageSize = 20,
  }) async {
    // ignore: avoid_print
    print('[ArticleRepo] fetchAndCacheArticles start page=$page');
    final resp = await _api.getArticles(
      category: category,
      difficulty: difficulty,
      search: search,
      page: page,
      pageSize: pageSize,
    );
    // ignore: avoid_print
    print('[ArticleRepo] resp status=${resp.status} msg=${resp.msg} '
        'items=${resp.data?.items.length} '
        'total=${resp.data?.pagination?.total}');
    if (!resp.isSuccess || resp.data == null) {
      throw RepositoryException(resp.msg.isEmpty ? '拉取文章失败' : resp.msg);
    }
    final items = resp.data!.items;
    if (items.isEmpty) {
      // ignore: avoid_print
      print('[ArticleRepo] WARNING: items is empty (后端没返回文章)');
      return (count: 0, total: 0, hasMore: false);
    }
    try {
      final companions = items.map(_articleToCompanion).toList();
      // ignore: avoid_print
      print('[ArticleRepo] built ${companions.length} companions');
      await _dao.upsertAll(companions);
      print('[ArticleRepo] upsertAll ok');
    } catch (e, st) {
      // ignore: avoid_print
      print('[ArticleRepo] ERROR during _articleToCompanion / upsertAll: $e');
      // ignore: avoid_print
      print(st);
      rethrow;
    }
    final total = resp.data!.pagination?.total ?? items.length;
    final hasMore = (page * pageSize) < total;
    // ignore: avoid_print
    print('[ArticleRepo] page=$page pageSize=$pageSize items=${items.length} '
        'total=$total hasMore=$hasMore');
    return (count: items.length, total: total, hasMore: hasMore);
  }

  /// 标记文章已下载/取消下载。
  Future<void> markDownloaded(int id, {required bool downloaded}) {
    return _dao.markDownloaded(id, downloaded: downloaded);
  }

  /// Drift 行 → 领域 Article（附加本地 isDownloaded 等）。
  Article toEntity(ArticleRow row) {
    return Article(
      id: row.id,
      title: row.title,
      content: row.content,
      category: row.category,
      difficulty: row.difficulty,
      wordCount: row.wordCount,
      isPublished: row.isPublished,
      isDownloaded: row.isDownloaded,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }

  /// 给 UI 用的「领域 Article 流」（已转好）。
  Stream<List<Article>> watchArticlesAsArticles({
    String? category,
    String? difficulty,
    String? keyword,
    bool onlyDownloaded = true,
  }) {
    return watchArticles(
      category: category,
      difficulty: difficulty,
      keyword: keyword,
      onlyDownloaded: onlyDownloaded,
    ).map((rows) => rows.map(toEntity).toList(growable: false));
  }

  /// 给详情页用的「单篇 Article 流」。
  Stream<Article?> watchArticleAsArticle(int id) {
    return watchArticle(id).map((r) => r == null ? null : toEntity(r));
  }

  // ---- 内部 ----

  ArticlesCompanion _articleToCompanion(Article a) {
    return ArticlesCompanion.insert(
      id: Value(a.id),
      title: a.title,
      content: a.content,
      category: Value(a.category),
      difficulty: Value(a.difficulty),
      wordCount: Value(a.wordCount),
      isPublished: Value(a.isPublished),
      // 服务端下发的已发布文章，本地视为"已下载"（用于离线阅读）
      isDownloaded: const Value(true),
      version: Value(a.version),
      createdAt: Value(a.createdAt ?? DateTime.now()),
      updatedAt: Value(a.updatedAt ?? DateTime.now()),
    );
  }
}

/// 仓储层通用异常。
class RepositoryException implements Exception {
  const RepositoryException(this.message);
  final String message;
  @override
  String toString() => message;
}
