import 'package:freezed_annotation/freezed_annotation.dart';

part 'stats_summary.freezed.dart';
part 'stats_summary.g.dart';

/// 学习统计模型（对应 GET /api/stats）。
@freezed
class StatsSummary with _$StatsSummary {
  const factory StatsSummary({
    /// 累计阅读总时长（秒）
    @Default(0) int totalReadTime,

    /// 已完成文章篇数
    @Default(0) int completedCount,

    /// 连续打卡天数
    @Default(0) int streakDays,

    /// 词汇量（生词本条数）
    @Default(0) int vocabularyCount,
  }) = _StatsSummary;

  factory StatsSummary.fromJson(Map<String, dynamic> json) =>
      _$StatsSummaryFromJson(json);
}
