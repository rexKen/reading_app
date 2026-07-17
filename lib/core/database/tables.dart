// 抑制 drift_dev 假阳性告警：要求列 getter 必须用 `=> text()()` 形式，
// 但其静态检查会错误地认为「必须直接返回字符串字面量」。
// 实际生成代码正常（wrote 14 output）。
// ignore_for_file: lines_longer_than_80_chars

import 'package:drift/drift.dart';

/// Drift 表定义。
///
/// 设计原则（离线优先 + 可同步）：
/// - 服务端下发的数据（[Articles]）直接用服务端 `id` 作为主键。
/// - 用户在本地产生的数据（进度/生词/收藏）使用本地自增 `id` 作为主键，
///   另用可空的 `serverId` 记录服务端主键；同步成功后回填 serverId。
/// - 所有可同步的表都带 `version` 和 `updatedAt`，用于 last-write-wins 冲突处理。

/// 用户表：本地只保存当前登录用户的基本信息，token 存 SecureStorage。
@DataClassName('UserRow')
class Users extends Table {
  /// 服务端用户 id
  IntColumn get id => integer()();

  TextColumn get username => text().withLength(min: 1, max: 50)();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 文章表：服务端下发，本地缓存以支持离线阅读。
@DataClassName('ArticleRow')
class Articles extends Table {
  /// 服务端文章 id
  IntColumn get id => integer()();

  TextColumn get title => text()();

  TextColumn get content => text()();

  /// tech / business / culture / daily
  TextColumn get category => text().withDefault(const Constant('daily'))();

  /// beginner / intermediate / advanced
  TextColumn get difficulty =>
      text().withDefault(const Constant('beginner'))();

  IntColumn get wordCount => integer().withDefault(const Constant(0))();

  BoolColumn get isPublished => boolean().withDefault(const Constant(true))();

  /// 本地标记：是否已「下载」到本地供离线阅读
  BoolColumn get isDownloaded => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 阅读进度表。
@DataClassName('ReadingProgressRow')
class ReadingProgress extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 服务端主键（同步后回填）
  IntColumn get serverId => integer().nullable()();

  IntColumn get userId => integer()();

  IntColumn get articleId => integer()();

  /// 最后阅读位置（滚动偏移，像素或百分比*100，前端约定）
  IntColumn get lastPosition => integer().withDefault(const Constant(0))();

  /// 完成百分比 0.00 ~ 100.00
  RealColumn get completionRate => real().withDefault(const Constant(0))();

  /// 累计阅读时长（秒）
  IntColumn get totalReadTime => integer().withDefault(const Constant(0))();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {userId, articleId},
      ];
}

/// 生词本。
@DataClassName('VocabularyRow')
class Vocabulary extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get serverId => integer().nullable()();

  IntColumn get userId => integer()();

  TextColumn get word => text().withLength(min: 1, max: 100)();

  TextColumn get definition => text().nullable()();

  TextColumn get contextSentence => text().nullable()();

  /// 收藏时所在文章（可空）
  IntColumn get articleId => integer().nullable()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  IntColumn get version => integer().withDefault(const Constant(1))();
}

/// 收藏文章表。
@DataClassName('FavoriteRow')
class Favorites extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get serverId => integer().nullable()();

  IntColumn get userId => integer()();

  IntColumn get articleId => integer()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {userId, articleId},
      ];
}

/// 同步队列：所有本地写操作都会在事务内追加一条记录。
@DataClassName('SyncQueueRow')
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 目标表名（见 [SyncTables]）。注意：避免覆盖 [Table.tableName] 字符串 getter。
  TextColumn get targetTable => text()();

  /// 目标记录的本地主键 id
  IntColumn get recordId => integer()();

  /// insert / update / delete（见 [SyncOperation]）
  TextColumn get operation => text()();

  /// 变更内容的 JSON 快照
  TextColumn get payload => text()();

  IntColumn get version => integer().withDefault(const Constant(1))();

  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// pending / synced / conflict（见 [SyncStatus]）
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// 重试次数
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
}

/// 各表最近一次成功 pull 的时间戳（用于增量拉取）。
@DataClassName('SyncStateRow')
class SyncState extends Table {
  /// 表名 key
  TextColumn get targetTable => text()();

  DateTimeColumn get lastSyncAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {targetTable};
}
