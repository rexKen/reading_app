// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VocabularyItemImpl _$$VocabularyItemImplFromJson(Map<String, dynamic> json) =>
    _$VocabularyItemImpl(
      id: (json['id'] as num?)?.toInt(),
      serverId: (json['server_id'] as num?)?.toInt(),
      userId: (json['user_id'] as num).toInt(),
      word: json['word'] as String,
      definition: json['definition'] as String?,
      contextSentence: json['context_sentence'] as String?,
      articleId: (json['article_id'] as num?)?.toInt(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      version: (json['version'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$$VocabularyItemImplToJson(
        _$VocabularyItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'server_id': instance.serverId,
      'user_id': instance.userId,
      'word': instance.word,
      'definition': instance.definition,
      'context_sentence': instance.contextSentence,
      'article_id': instance.articleId,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'version': instance.version,
    };
