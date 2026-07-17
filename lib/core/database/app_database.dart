import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/article_dao.dart';
import 'daos/favorite_dao.dart';
import 'daos/reading_progress_dao.dart';
import 'daos/sync_dao.dart';
import 'daos/user_dao.dart';
import 'daos/vocabulary_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// 应用本地数据库（Drift / SQLite）。
///
/// 离线优先架构下，UI 层始终只读本地数据库；DAO 与同步引擎将在后续块中挂载。
/// 运行 `dart run build_runner build` 生成 `app_database.g.dart`。
@DriftDatabase(
  tables: [
    Users,
    Articles,
    ReadingProgress,
    Vocabulary,
    Favorites,
    SyncQueue,
    SyncState,
  ],
  daos: [
    UserDao,
    ArticleDao,
    ReadingProgressDao,
    VocabularyDao,
    FavoriteDao,
    SyncDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  /// 测试用：内存数据库入口在 block 中通过传入 executor 实现。
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // 初始化各表的同步时间戳记录
          for (final table in SyncTablesRegistry.all) {
            await into(syncState).insert(
              SyncStateCompanion.insert(
                targetTable: table,
                lastSyncAt: const Value(null),
              ),
              mode: InsertMode.insertOrIgnore,
            );
          }
        },
      );

  /// 打开本地数据库。
  /// - 真机/桌面：drift_flutter 自动选用 sqlite3_flutter_libs 的原生库。
  /// - web：强制 web:true 提供 wasm 资产路径；运行时若找不到 wasm 资源会报错。
  ///   本项目没有为 web 导出 wasm 资产，因此 web 端不建议作为主调试平台。
  static QueryExecutor _open() => driftDatabase(
        name: 'reading_app',
        web: DriftWebOptions(
          sqlite3Wasm: Uri.parse('sqlite3.wasm'),
          driftWorker: Uri.parse('drift_worker.js'),
        ),
      );
}

/// 需要维护同步状态的表名集合（引用常量，避免循环依赖）。
class SyncTablesRegistry {
  static const List<String> all = [
    'articles',
    'reading_progress',
    'vocabulary',
    'favorites',
  ];
}
