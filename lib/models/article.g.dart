// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'article.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ArticleImpl _$$ArticleImplFromJson(Map<String, dynamic> json) =>
    _$ArticleImpl(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      content: json['content'] as String? ?? '',
      category: json['category'] as String? ?? 'daily',
      difficulty: json['difficulty'] as String? ?? 'beginner',
      wordCount: (json['word_count'] as num?)?.toInt() ?? 0,
      isPublished: json['is_published'] as bool? ?? true,
      isDownloaded: json['is_downloaded'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      version: (json['version'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$$ArticleImplToJson(_$ArticleImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'content': instance.content,
      'category': instance.category,
      'difficulty': instance.difficulty,
      'word_count': instance.wordCount,
      'is_published': instance.isPublished,
      'is_downloaded': instance.isDownloaded,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'version': instance.version,
    };
