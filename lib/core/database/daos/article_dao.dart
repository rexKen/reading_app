import 'package:drift/drift.dart';

import '../../constants/app_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'article_dao.g.dart';

/// 文章 DAO：服务端下发数据，本地缓存以支持离线阅读。
///
/// 文章为只读内容，客户端不产生上行变更，因此写操作不入 sync_queue。
@DriftAccessor(tables: [Articles])
class ArticleDao extends DatabaseAccessor<AppDatabase> with _$ArticleDaoMixin {
  ArticleDao(super.db);

  /// 批量写入/更新文章（同步 pull 时使用）。
  ///
  /// 永远用 `INSERT OR REPLACE`（Drift 的 `onConflict: DoUpdate`）：
  /// - 已存在的主键 → UPDATE 该行字段
  /// - 不存在 → INSERT
  /// - 本地有但服务端不返回的文章 → 保留（不影响）
  ///
  /// **不 DELETE articles**：会触发 `favorites.ON DELETE CASCADE` 把收藏删光，
  /// 还会 `vocabulary.article_id SET NULL`。
  Future<void> upsertAll(List<ArticlesCompanion> items) async {
    await batch((b) {
      for (final item in items) {
        // 用 onConflict: DoUpdate 替换已存在的主键
        b.insert(articles, item, onConflict: DoUpdate((_) => item));
      }
    });
  }

  /// 监听文章列表，支持分类 / 难度 / 关键字筛选，仅返回已下载的文章。
  Stream<List<ArticleRow>> watchArticles({
    String? category,
    String? difficulty,
    String? keyword,
    bool onlyDownloaded = true,
  }) {
    final query = select(articles);
    query.where((t) => t.isPublished.equals(true));
    if (onlyDownloaded) {
      query.where((t) => t.isDownloaded.equals(true));
    }
    if (category != null && category.isNotEmpty) {
      query.where((t) => t.category.equals(category));
    }
    if (difficulty != null && difficulty.isNotEmpty) {
      query.where((t) => t.difficulty.equals(difficulty));
    }
    if (keyword != null && keyword.isNotEmpty) {
      query.where((t) => t.title.like('%$keyword%'));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch();
  }

  /// 读取单篇文章。
  Future<ArticleRow?> findById(int id) =>
      (select(articles)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// 监听单篇文章。
  Stream<ArticleRow?> watchById(int id) =>
      (select(articles)..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// 标记文章已下载。
  Future<void> markDownloaded(int id, {bool downloaded = true}) {
    return (update(articles)..where((t) => t.id.equals(id)))
        .write(ArticlesCompanion(isDownloaded: Value(downloaded)));
  }

  /// 统计已完成阅读的文章数（配合 reading_progress，供统计页兜底使用）。
  Future<int> countDownloaded() async {
    final count = countAll();
    final query = selectOnly(articles)
      ..addColumns([count])
      ..where(articles.isDownloaded.equals(true));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// 各分类计数（供列表页顶部筛选展示，可选）。
  Future<Map<String, int>> countByCategory() async {
    final result = <String, int>{};
    for (final c in ArticleCategory.values) {
      final count = countAll();
      final query = selectOnly(articles)
        ..addColumns([count])
        ..where(articles.category.equals(c) & articles.isDownloaded.equals(true));
      final row = await query.getSingle();
      result[c] = row.read(count) ?? 0;
    }
    return result;
  }
}
