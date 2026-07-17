import 'package:json_annotation/json_annotation.dart';

part 'sync_dto.g.dart';

/// 单条客户端变更，对齐 `POST /api/sync/push` 的 changes 元素。
@JsonSerializable()
class SyncChange {
  const SyncChange({
    required this.table,
    required this.recordId,
    required this.operation,
    required this.payload,
    required this.version,
    required this.updatedAt,
  });

  final String table;

  /// 客户端本地记录 id（服务端据此在 merged 回执里对应回来）
  final int recordId;

  /// insert / update / delete
  final String operation;

  /// 变更内容
  final Map<String, dynamic> payload;

  final int version;
  final String updatedAt;

  factory SyncChange.fromJson(Map<String, dynamic> json) =>
      _$SyncChangeFromJson(json);
  Map<String, dynamic> toJson() => _$SyncChangeToJson(this);
}

/// push 请求体。
@JsonSerializable()
class SyncPushRequest {
  const SyncPushRequest({required this.changes});

  final List<SyncChange> changes;

  factory SyncPushRequest.fromJson(Map<String, dynamic> json) =>
      _$SyncPushRequestFromJson(json);
  Map<String, dynamic> toJson() => _$SyncPushRequestToJson(this);
}

/// 合并成功回执：告知客户端服务端分配的 id 与最新 version。
@JsonSerializable()
class SyncMergedItem {
  const SyncMergedItem({
    required this.table,
    required this.recordId,
    required this.serverId,
    required this.version,
    this.updatedAt,
  });

  final String table;
  final int recordId; // 客户端本地 id
  final int serverId; // 服务端分配的 id
  final int version;
  final String? updatedAt;

  factory SyncMergedItem.fromJson(Map<String, dynamic> json) =>
      _$SyncMergedItemFromJson(json);
  Map<String, dynamic> toJson() => _$SyncMergedItemToJson(this);
}

/// 冲突回执：服务端 version 更高，返回服务端当前记录。
@JsonSerializable()
class SyncConflictItem {
  const SyncConflictItem({
    required this.table,
    required this.recordId,
    required this.serverRecord,
    required this.version,
  });

  final String table;
  final int recordId;
  final Map<String, dynamic> serverRecord;
  final int version;

  factory SyncConflictItem.fromJson(Map<String, dynamic> json) =>
      _$SyncConflictItemFromJson(json);
  Map<String, dynamic> toJson() => _$SyncConflictItemToJson(this);
}

/// push 响应体。
@JsonSerializable()
class SyncPushResult {
  const SyncPushResult({
    this.success = true,
    this.merged = const [],
    this.conflicts = const [],
  });

  final bool success;
  final List<SyncMergedItem> merged;
  final List<SyncConflictItem> conflicts;

  factory SyncPushResult.fromJson(Map<String, dynamic> json) =>
      _$SyncPushResultFromJson(json);
  Map<String, dynamic> toJson() => _$SyncPushResultToJson(this);
}

/// pull 请求体：各表最近一次同步时间（ISO 字符串，可空）。
@JsonSerializable()
class SyncPullRequest {
  const SyncPullRequest({required this.lastSyncTimes});

  final Map<String, String?> lastSyncTimes;

  factory SyncPullRequest.fromJson(Map<String, dynamic> json) =>
      _$SyncPullRequestFromJson(json);
  Map<String, dynamic> toJson() => _$SyncPullRequestToJson(this);
}

/// pull 响应体：各表增量数据（原始 JSON，由同步引擎解析写回对应表）。
@JsonSerializable()
class SyncPullResult {
  const SyncPullResult({
    this.articles = const [],
    this.readingProgress = const [],
    this.vocabulary = const [],
    this.favorites = const [],
    this.serverTime,
  });

  final List<Map<String, dynamic>> articles;
  final List<Map<String, dynamic>> readingProgress;
  final List<Map<String, dynamic>> vocabulary;
  final List<Map<String, dynamic>> favorites;

  /// 服务端当前时间，客户端据此更新 last_sync_at。
  final String? serverTime;

  factory SyncPullResult.fromJson(Map<String, dynamic> json) =>
      _$SyncPullResultFromJson(json);
  Map<String, dynamic> toJson() => _$SyncPullResultToJson(this);
}
