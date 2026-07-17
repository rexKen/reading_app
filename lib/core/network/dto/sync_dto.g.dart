// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncChange _$SyncChangeFromJson(Map<String, dynamic> json) => SyncChange(
      table: json['table'] as String,
      recordId: (json['record_id'] as num).toInt(),
      operation: json['operation'] as String,
      payload: json['payload'] as Map<String, dynamic>,
      version: (json['version'] as num).toInt(),
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$SyncChangeToJson(SyncChange instance) =>
    <String, dynamic>{
      'table': instance.table,
      'record_id': instance.recordId,
      'operation': instance.operation,
      'payload': instance.payload,
      'version': instance.version,
      'updated_at': instance.updatedAt,
    };

SyncPushRequest _$SyncPushRequestFromJson(Map<String, dynamic> json) =>
    SyncPushRequest(
      changes: (json['changes'] as List<dynamic>)
          .map((e) => SyncChange.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SyncPushRequestToJson(SyncPushRequest instance) =>
    <String, dynamic>{
      'changes': instance.changes.map((e) => e.toJson()).toList(),
    };

SyncMergedItem _$SyncMergedItemFromJson(Map<String, dynamic> json) =>
    SyncMergedItem(
      table: json['table'] as String,
      recordId: (json['record_id'] as num).toInt(),
      serverId: (json['server_id'] as num).toInt(),
      version: (json['version'] as num).toInt(),
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$SyncMergedItemToJson(SyncMergedItem instance) =>
    <String, dynamic>{
      'table': instance.table,
      'record_id': instance.recordId,
      'server_id': instance.serverId,
      'version': instance.version,
      'updated_at': instance.updatedAt,
    };

SyncConflictItem _$SyncConflictItemFromJson(Map<String, dynamic> json) =>
    SyncConflictItem(
      table: json['table'] as String,
      recordId: (json['record_id'] as num).toInt(),
      serverRecord: json['server_record'] as Map<String, dynamic>,
      version: (json['version'] as num).toInt(),
    );

Map<String, dynamic> _$SyncConflictItemToJson(SyncConflictItem instance) =>
    <String, dynamic>{
      'table': instance.table,
      'record_id': instance.recordId,
      'server_record': instance.serverRecord,
      'version': instance.version,
    };

SyncPushResult _$SyncPushResultFromJson(Map<String, dynamic> json) =>
    SyncPushResult(
      success: json['success'] as bool? ?? true,
      merged: (json['merged'] as List<dynamic>?)
              ?.map((e) => SyncMergedItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      conflicts: (json['conflicts'] as List<dynamic>?)
              ?.map((e) => SyncConflictItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$SyncPushResultToJson(SyncPushResult instance) =>
    <String, dynamic>{
      'success': instance.success,
      'merged': instance.merged.map((e) => e.toJson()).toList(),
      'conflicts': instance.conflicts.map((e) => e.toJson()).toList(),
    };

SyncPullRequest _$SyncPullRequestFromJson(Map<String, dynamic> json) =>
    SyncPullRequest(
      lastSyncTimes: Map<String, String?>.from(json['last_sync_times'] as Map),
    );

Map<String, dynamic> _$SyncPullRequestToJson(SyncPullRequest instance) =>
    <String, dynamic>{
      'last_sync_times': instance.lastSyncTimes,
    };

SyncPullResult _$SyncPullResultFromJson(Map<String, dynamic> json) =>
    SyncPullResult(
      articles: (json['articles'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      readingProgress: (json['reading_progress'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      vocabulary: (json['vocabulary'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      favorites: (json['favorites'] as List<dynamic>?)
              ?.map((e) => e as Map<String, dynamic>)
              .toList() ??
          const [],
      serverTime: json['server_time'] as String?,
    );

Map<String, dynamic> _$SyncPullResultToJson(SyncPullResult instance) =>
    <String, dynamic>{
      'articles': instance.articles,
      'reading_progress': instance.readingProgress,
      'vocabulary': instance.vocabulary,
      'favorites': instance.favorites,
      'server_time': instance.serverTime,
    };
