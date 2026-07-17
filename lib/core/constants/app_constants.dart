/// 全局常量：分类、难度、同步表名、同步操作类型。
///
/// 这些常量在 Drift 表、API DTO、同步引擎之间共享，
/// 保持与后端 MySQL 的 ENUM 取值一致。
library;

/// 文章分类（对应后端 articles.category ENUM）
class ArticleCategory {
  static const String tech = 'tech'; // 科技
  static const String business = 'business'; // 商业
  static const String culture = 'culture'; // 文化
  static const String daily = 'daily'; // 日常

  static const List<String> values = [tech, business, culture, daily];

  /// 中文展示名
  static String label(String value) => switch (value) {
        tech => '科技',
        business => '商业',
        culture => '文化',
        daily => '日常',
        _ => value,
      };
}

/// 文章难度（对应后端 articles.difficulty ENUM）
class ArticleDifficulty {
  static const String beginner = 'beginner';
  static const String intermediate = 'intermediate';
  static const String advanced = 'advanced';

  static const List<String> values = [beginner, intermediate, advanced];

  static String label(String value) => switch (value) {
        beginner => '初级',
        intermediate => '中级',
        advanced => '高级',
        _ => value,
      };
}

/// 同步队列涉及的表名（与后端 sync/push 的 table 字段一致）
class SyncTables {
  static const String articles = 'articles';
  static const String readingProgress = 'reading_progress';
  static const String vocabulary = 'vocabulary';
  static const String favorites = 'favorites';

  /// 参与「上行同步」的表（用户产生的数据）
  static const List<String> uploadable = [
    readingProgress,
    vocabulary,
    favorites,
  ];

  /// 参与「下行同步」的表（服务端下发的数据）
  static const List<String> downloadable = [
    articles,
    readingProgress,
    vocabulary,
    favorites,
  ];
}

/// 同步操作类型（对应后端 sync/push 的 operation 字段）
class SyncOperation {
  static const String insert = 'insert';
  static const String update = 'update';
  static const String delete = 'delete';
}

/// 同步队列条目的处理状态（仅本地使用）
class SyncStatus {
  static const String pending = 'pending'; // 待同步
  static const String synced = 'synced'; // 已同步
  static const String conflict = 'conflict'; // 冲突（服务端版本更高）
}
