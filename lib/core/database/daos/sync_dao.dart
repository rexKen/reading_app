import 'package:drift/drift.dart';

import '../../constants/app_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'sync_dao.g.dart';

/// 同步队列与同步状态 DAO。
///
/// 供同步引擎（block 5）消费；业务 DAO 通过 [enqueue] 追加变更。
@DriftAccessor(tables: [SyncQueue, SyncState])
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  SyncDao(super.db);

  /// 追加一条同步队列记录（通常在业务事务内调用）。
  Future<void> enqueue(SyncQueueCompanion entry) =>
      into(syncQueue).insert(entry);

  /// 取出所有待同步的队列条目（按创建时间升序）。
  Future<List<SyncQueueRow>> pendingEntries() {
    return (select(syncQueue)
          ..where((t) => t.status.equals(SyncStatus.pending))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// 标记队列条目为已同步。
  Future<void> markSynced(int id) {
    return (update(syncQueue)..where((t) => t.id.equals(id)))
        .write(const SyncQueueCompanion(status: Value(SyncStatus.synced)));
  }

  /// 标记冲突并累加重试次数。
  Future<void> markConflict(int id) async {
    final row = await (select(syncQueue)..where((t) => t.id.equals(id)))
        .getSingle();
    await (update(syncQueue)..where((t) => t.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value(SyncStatus.conflict),
        retryCount: Value(row.retryCount + 1),
      ),
    );
  }

  /// 清理已同步的队列条目。
  Future<int> clearSynced() {
    return (delete(syncQueue)..where((t) => t.status.equals(SyncStatus.synced)))
        .go();
  }

  /// 读取某表最近一次成功 pull 的时间。
  Future<DateTime?> lastSyncAt(String tableName) async {
    final row = await (select(syncState)
          ..where((t) => t.targetTable.equals(tableName)))
        .getSingleOrNull();
    return row?.lastSyncAt;
  }

  /// 读取所有表的最近同步时间（用于 pull 请求体）。
  Future<Map<String, DateTime?>> allLastSyncTimes() async {
    final rows = await select(syncState).get();
    return {for (final r in rows) r.targetTable: r.lastSyncAt};
  }

  /// 更新某表的最近同步时间。
  Future<void> updateLastSyncAt(String tableName, DateTime time) {
    return into(syncState).insertOnConflictUpdate(
      SyncStateCompanion.insert(
        targetTable: tableName,
        lastSyncAt: Value(time),
      ),
    );
  }
}
