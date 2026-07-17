// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReadingProgressEntityImpl _$$ReadingProgressEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$ReadingProgressEntityImpl(
      id: (json['id'] as num?)?.toInt(),
      serverId: (json['server_id'] as num?)?.toInt(),
      userId: (json['user_id'] as num).toInt(),
      articleId: (json['article_id'] as num).toInt(),
      lastPosition: (json['last_position'] as num?)?.toInt() ?? 0,
      completionRate: (json['completion_rate'] as num?)?.toDouble() ?? 0,
      totalReadTime: (json['total_read_time'] as num?)?.toInt() ?? 0,
      isCompleted: json['is_completed'] as bool? ?? false,
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      version: (json['version'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$$ReadingProgressEntityImplToJson(
        _$ReadingProgressEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'server_id': instance.serverId,
      'user_id': instance.userId,
      'article_id': instance.articleId,
      'last_position': instance.lastPosition,
      'completion_rate': instance.completionRate,
      'total_read_time': instance.totalReadTime,
      'is_completed': instance.isCompleted,
      'updated_at': instance.updatedAt?.toIso8601String(),
      'version': instance.version,
    };
