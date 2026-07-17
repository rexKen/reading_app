import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show Value;

import '../constants/app_constants.dart';
import '../database/app_database.dart';
import '../database/tables.dart';
import '../network/api_service.dart';
import '../network/dto/sync_dto.dart';

/// 离线优先同步引擎。
///
/// 同步策略：last-write-wins by `version`。
/// push 处理回执：
/// - merged → 回填 serverId + version + 标记 synced
/// - conflict → 用服务端版本覆盖本地（服务端胜出）+ 队列条目 mark conflict
class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    required ApiService api,
  })  : _db = db,
        _api = api;

  final AppDatabase _db;
  final ApiService _api;

  bool _running = false;
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  /// 全局同步入口（幂等）；触发后立即返回 false 表示已在运行。
  Future<bool> syncNow() async {
    if (_running) return false;
    _running = true;
    try {
      await push();
      await pull();
      return true;
    } catch (e) {
      _log('sync error: $e');
      return false;
    } finally {
      _running = false;
    }
  }

  /// 启动网络监听：网络恢复时自动同步。
  void startConnectivityWatcher() {
    _connSub ??= Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) syncNow();
    });
  }

  Future<void> dispose() async {
    await _connSub?.cancel();
  }

  // ---------------- push ----------------

  Future<void> push() async {
    final entries = await _db.syncDao.pendingEntries();
    if (entries.isEmpty) return;

    final changes = entries.map(_entryToChange).toList(growable: false);
    final resp = await _api.syncPush(SyncPushRequest(changes: changes));
    if (!resp.isSuccess || resp.data == null) {
      _log('push failed: ${resp.msg}');
      return;
    }
    final result = resp.data!;

    for (final m in result.merged) {
      await _applyMerged(m);
    }
    for (final c in result.conflicts) {
      await _db.syncDao.markConflict(c.recordId);
      await _applyServerRecord(c.table, c.serverRecord);
    }

    await _db.syncDao.clearSynced();
  }

  // ---------------- pull ----------------

  Future<void> pull() async {
    final lastTimes = await _db.syncDao.allLastSyncTimes();
    final req = SyncPullRequest(
      lastSyncTimes: {
        for (final e in lastTimes.entries)
          e.key: e.value?.toUtc().toIso8601String(),
      },
    );
    final resp = await _api.syncPull(req);
    if (!resp.isSuccess || resp.data == null) {
      _log('pull failed: ${resp.msg}');
      return;
    }
    final result = resp.data!;
    await _applyPulled(result);
    final serverTime = result.serverTime;
    if (serverTime != null) {
      final ts =
          DateTime.tryParse(serverTime)?.toUtc() ?? DateTime.now().toUtc();
      for (final t in SyncTables.downloadable) {
        await _db.syncDao.updateLastSyncAt(t, ts);
      }
    }
  }

  // ---------------- merged 回执 ----------------

  Future<void> _applyMerged(SyncMergedItem m) async {
    final entry = await (_db.select(_db.syncQueue)
          ..where((t) => t.id.equals(m.recordId)))
        .getSingleOrNull();
    if (entry == null) return;
    switch (m.table) {
      case SyncTables.readingProgress:
        await (_db.update(_db.readingProgress)
              ..where((t) => t.id.equals(entry.recordId)))
            .write(ReadingProgressCompanion(
          serverId: Value(m.serverId),
          version: Value(m.version),
        ));
        break;
      case SyncTables.vocabulary:
        await (_db.update(_db.vocabulary)
              ..where((t) => t.id.equals(entry.recordId)))
            .write(VocabularyCompanion(
          serverId: Value(m.serverId),
          version: Value(m.version),
        ));
        break;
      case SyncTables.favorites:
        await (_db.update(_db.favorites)
              ..where((t) => t.id.equals(entry.recordId)))
            .write(FavoritesCompanion(
          serverId: Value(m.serverId),
          version: Value(m.version),
        ));
        break;
    }
    await _db.syncDao.markSynced(entry.id);
  }

  // ---------------- 单条服务端记录覆盖本地 ----------------

  /// 「服务端胜出」或「pull 拉到的增量」都用这个统一应用：
  /// - 先按 serverId 查
  /// - 查到 → update；查不到 → insert
  Future<void> _applyServerRecord(
    String table,
    Map<String, dynamic> raw,
  ) async {
    final serverVersion = (raw['version'] as int?) ?? 0;
    final now = DateTime.now().toUtc();

    if (table == SyncTables.articles) {
      final id = raw['id'] as int?;
      if (id == null) return;
      final existing = await (_db.select(_db.articles)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.articles).insert(
              ArticlesCompanion.insert(
                id: Value(id),
                title: (raw['title'] as String?) ?? '',
                content: (raw['content'] as String?) ?? '',
              ),
            );
      } else {
        await (_db.update(_db.articles)..where((t) => t.id.equals(id)))
            .write(ArticlesCompanion(
          title: Value((raw['title'] as String?) ?? existing.title),
          content: Value((raw['content'] as String?) ?? existing.content),
          category: Value((raw['category'] as String?) ?? existing.category),
          difficulty:
              Value((raw['difficulty'] as String?) ?? existing.difficulty),
          wordCount: Value((raw['word_count'] as int?) ?? existing.wordCount),
          isPublished:
              Value((raw['is_published'] as bool?) ?? existing.isPublished),
          isDownloaded: const Value(true),
          updatedAt: Value(now),
          version: Value(serverVersion),
        ));
      }
      return;
    }

    if (table == SyncTables.readingProgress) {
      final id = raw['id'] as int?;
      if (id == null) return;
      final existing = await (_db.select(_db.readingProgress)
            ..where((t) => t.serverId.equalsNullable(id)))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.readingProgress).insert(
              ReadingProgressCompanion.insert(
                userId: (raw['user_id'] as int?) ?? 0,
                articleId: (raw['article_id'] as int?) ?? 0,
                serverId: Value(id),
                lastPosition: Value((raw['last_position'] as int?) ?? 0),
                completionRate:
                    Value(_toDouble(raw['completion_rate']) ?? 0),
                // 服务端可能为 0（admin 没进度），仍接受；后续本地累计会增长
                totalReadTime: Value((raw['total_read_time'] as int?) ?? 0),
                isCompleted: Value((raw['is_completed'] as bool?) ?? false),
                updatedAt: Value(now),
                version: Value(serverVersion),
              ),
            );
      } else {
        // 取 max(existing, server)，绝不让服务端的旧 0 覆盖本地累计值
        final serverTotal = (raw['total_read_time'] as int?) ?? 0;
        final newTotal = serverTotal > existing.totalReadTime
            ? serverTotal
            : existing.totalReadTime;
        await (_db.update(_db.readingProgress)
              ..where((t) => t.id.equals(existing.id)))
            .write(ReadingProgressCompanion(
          serverId: Value(id),
          lastPosition: Value((raw['last_position'] as int?) ?? 0),
          completionRate:
              Value(_toDouble(raw['completion_rate']) ?? 0),
          totalReadTime: Value(newTotal),
          isCompleted: Value((raw['is_completed'] as bool?) ?? false),
          updatedAt: Value(now),
          version: Value(serverVersion),
        ));
      }
      return;
    }

    if (table == SyncTables.vocabulary) {
      final id = raw['id'] as int?;
      if (id == null) return;
      final existing = await (_db.select(_db.vocabulary)
            ..where((t) => t.serverId.equalsNullable(id)))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.vocabulary).insert(
              VocabularyCompanion.insert(
                userId: (raw['user_id'] as int?) ?? 0,
                word: (raw['word'] as String?) ?? '',
                definition: Value(raw['definition'] as String?),
                contextSentence:
                    Value(raw['context_sentence'] as String?),
                articleId: Value(raw['article_id'] as int?),
                serverId: Value(id),
                createdAt: Value(now),
                updatedAt: Value(now),
                version: Value(serverVersion),
              ),
            );
      } else {
        await (_db.update(_db.vocabulary)
              ..where((t) => t.id.equals(existing.id)))
            .write(VocabularyCompanion(
          serverId: Value(id),
          definition: Value(raw['definition'] as String?),
          contextSentence: Value(raw['context_sentence'] as String?),
          articleId: Value(raw['article_id'] as int?),
          updatedAt: Value(now),
          version: Value(serverVersion),
        ));
      }
      return;
    }

    if (table == SyncTables.favorites) {
      final id = raw['id'] as int?;
      if (id == null) return;
      final existing = await (_db.select(_db.favorites)
            ..where((t) => t.serverId.equalsNullable(id)))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.favorites).insert(
              FavoritesCompanion.insert(
                userId: (raw['user_id'] as int?) ?? 0,
                articleId: (raw['article_id'] as int?) ?? 0,
                serverId: Value(id),
                version: Value(serverVersion),
              ),
            );
      } else {
        await (_db.update(_db.favorites)
              ..where((t) => t.id.equals(existing.id)))
            .write(FavoritesCompanion(
          serverId: Value(id),
          version: Value(serverVersion),
        ));
      }
      return;
    }
  }

  // ---------------- pull 全量 ----------------

  Future<void> _applyPulled(SyncPullResult pull) async {
    for (final raw in pull.articles) {
      await _applyServerRecord(SyncTables.articles, raw);
    }
    for (final raw in pull.readingProgress) {
      await _applyServerRecord(SyncTables.readingProgress, raw);
    }
    for (final raw in pull.vocabulary) {
      await _applyServerRecord(SyncTables.vocabulary, raw);
    }
    for (final raw in pull.favorites) {
      await _applyServerRecord(SyncTables.favorites, raw);
    }
  }

  // ---------------- 工具 ----------------

  SyncChange _entryToChange(SyncQueueRow e) {
    return SyncChange(
      table: e.targetTable,
      recordId: e.id,
      operation: e.operation,
      payload: _decodePayload(e.payload),
      version: e.version,
      updatedAt: e.updatedAt.toUtc().toIso8601String(),
    );
  }

  Map<String, dynamic> _decodePayload(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return const {};
    }
  }

  double? _toDouble(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  void _log(String msg) {
    // ignore: avoid_print
    print('[SyncEngine] $msg');
  }
}
