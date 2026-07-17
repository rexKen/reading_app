// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StatsSummaryImpl _$$StatsSummaryImplFromJson(Map<String, dynamic> json) =>
    _$StatsSummaryImpl(
      totalReadTime: (json['total_read_time'] as num?)?.toInt() ?? 0,
      completedCount: (json['completed_count'] as num?)?.toInt() ?? 0,
      streakDays: (json['streak_days'] as num?)?.toInt() ?? 0,
      vocabularyCount: (json['vocabulary_count'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$StatsSummaryImplToJson(_$StatsSummaryImpl instance) =>
    <String, dynamic>{
      'total_read_time': instance.totalReadTime,
      'completed_count': instance.completedCount,
      'streak_days': instance.streakDays,
      'vocabulary_count': instance.vocabularyCount,
    };
