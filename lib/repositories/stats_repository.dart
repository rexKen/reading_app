import 'dart:async';

import '../core/database/app_database.dart';
import '../core/network/api_service.dart';
import '../models/stats_summary.dart';

/// 学习统计仓储：
/// - 优先调用 `GET /api/stats`（服务端汇总）。
/// - 失败 / 离线下回退到本地汇总，便于统计页永远有数据。
class StatsRepository {
  StatsRepository({required ApiService api, required AppDatabase db})
      : _api = api,
        _db = db;

  final ApiService _api;
  final AppDatabase _db;

  /// 优先拉远端；失败则本地汇总。
  Future<StatsSummary> fetchStats() async {
    try {
      final resp = await _api.getStats();
      if (resp.isSuccess && resp.data != null) return resp.data!;
    } catch (_) {}
    return _localSummary();
  }

  Future<StatsSummary> _localSummary() async {
    final progressRows = await _db.select(_db.readingProgress).get();
    final vocabRows = await _db.select(_db.vocabulary).get();

    final totalReadTime =
        progressRows.fold<int>(0, (acc, p) => acc + p.totalReadTime);
    final completedCount =
        progressRows.where((p) => p.isCompleted).length;
    final streakDays = _calcStreak(progressRows);
    final vocabularyCount = vocabRows.length;

    return StatsSummary(
      totalReadTime: totalReadTime,
      completedCount: completedCount,
      streakDays: streakDays,
      vocabularyCount: vocabularyCount,
    );
  }

  /// 连续打卡：从今天往前，若某天有阅读或完成文章则算 1 天。
  int _calcStreak(List<ReadingProgressRow> rows) {
    if (rows.isEmpty) return 0;
    final datesWithActivity = <DateTime>{
      for (final p in rows)
        if (p.isCompleted || p.totalReadTime > 0)
          DateTime(p.updatedAt.year, p.updatedAt.month, p.updatedAt.day),
    };
    if (datesWithActivity.isEmpty) return 0;
    int streak = 0;
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    while (datesWithActivity.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
