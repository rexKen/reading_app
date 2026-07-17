// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FavoriteImpl _$$FavoriteImplFromJson(Map<String, dynamic> json) =>
    _$FavoriteImpl(
      id: (json['id'] as num?)?.toInt(),
      serverId: (json['server_id'] as num?)?.toInt(),
      userId: (json['user_id'] as num).toInt(),
      articleId: (json['article_id'] as num).toInt(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      version: (json['version'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$$FavoriteImplToJson(_$FavoriteImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'server_id': instance.serverId,
      'user_id': instance.userId,
      'article_id': instance.articleId,
      'created_at': instance.createdAt?.toIso8601String(),
      'version': instance.version,
    };
