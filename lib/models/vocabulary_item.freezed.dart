// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vocabulary_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

VocabularyItem _$VocabularyItemFromJson(Map<String, dynamic> json) {
  return _VocabularyItem.fromJson(json);
}

/// @nodoc
mixin _$VocabularyItem {
  int? get id => throw _privateConstructorUsedError; // 本地主键
  int? get serverId => throw _privateConstructorUsedError;
  int get userId => throw _privateConstructorUsedError;
  String get word => throw _privateConstructorUsedError;
  String? get definition => throw _privateConstructorUsedError;
  String? get contextSentence => throw _privateConstructorUsedError;
  int? get articleId => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;

  /// Serializes this VocabularyItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VocabularyItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VocabularyItemCopyWith<VocabularyItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VocabularyItemCopyWith<$Res> {
  factory $VocabularyItemCopyWith(
          VocabularyItem value, $Res Function(VocabularyItem) then) =
      _$VocabularyItemCopyWithImpl<$Res, VocabularyItem>;
  @useResult
  $Res call(
      {int? id,
      int? serverId,
      int userId,
      String word,
      String? definition,
      String? contextSentence,
      int? articleId,
      DateTime? createdAt,
      DateTime? updatedAt,
      int version});
}

/// @nodoc
class _$VocabularyItemCopyWithImpl<$Res, $Val extends VocabularyItem>
    implements $VocabularyItemCopyWith<$Res> {
  _$VocabularyItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VocabularyItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? serverId = freezed,
    Object? userId = null,
    Object? word = null,
    Object? definition = freezed,
    Object? contextSentence = freezed,
    Object? articleId = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? version = null,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      serverId: freezed == serverId
          ? _value.serverId
          : serverId // ignore: cast_nullable_to_non_nullable
              as int?,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      word: null == word
          ? _value.word
          : word // ignore: cast_nullable_to_non_nullable
              as String,
      definition: freezed == definition
          ? _value.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as String?,
      contextSentence: freezed == contextSentence
          ? _value.contextSentence
          : contextSentence // ignore: cast_nullable_to_non_nullable
              as String?,
      articleId: freezed == articleId
          ? _value.articleId
          : articleId // ignore: cast_nullable_to_non_nullable
              as int?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$VocabularyItemImplCopyWith<$Res>
    implements $VocabularyItemCopyWith<$Res> {
  factory _$$VocabularyItemImplCopyWith(_$VocabularyItemImpl value,
          $Res Function(_$VocabularyItemImpl) then) =
      __$$VocabularyItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int? id,
      int? serverId,
      int userId,
      String word,
      String? definition,
      String? contextSentence,
      int? articleId,
      DateTime? createdAt,
      DateTime? updatedAt,
      int version});
}

/// @nodoc
class __$$VocabularyItemImplCopyWithImpl<$Res>
    extends _$VocabularyItemCopyWithImpl<$Res, _$VocabularyItemImpl>
    implements _$$VocabularyItemImplCopyWith<$Res> {
  __$$VocabularyItemImplCopyWithImpl(
      _$VocabularyItemImpl _value, $Res Function(_$VocabularyItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of VocabularyItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? serverId = freezed,
    Object? userId = null,
    Object? word = null,
    Object? definition = freezed,
    Object? contextSentence = freezed,
    Object? articleId = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? version = null,
  }) {
    return _then(_$VocabularyItemImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      serverId: freezed == serverId
          ? _value.serverId
          : serverId // ignore: cast_nullable_to_non_nullable
              as int?,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as int,
      word: null == word
          ? _value.word
          : word // ignore: cast_nullable_to_non_nullable
              as String,
      definition: freezed == definition
          ? _value.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as String?,
      contextSentence: freezed == contextSentence
          ? _value.contextSentence
          : contextSentence // ignore: cast_nullable_to_non_nullable
              as String?,
      articleId: freezed == articleId
          ? _value.articleId
          : articleId // ignore: cast_nullable_to_non_nullable
              as int?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$VocabularyItemImpl implements _VocabularyItem {
  const _$VocabularyItemImpl(
      {this.id,
      this.serverId,
      required this.userId,
      required this.word,
      this.definition,
      this.contextSentence,
      this.articleId,
      this.createdAt,
      this.updatedAt,
      this.version = 1});

  factory _$VocabularyItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$VocabularyItemImplFromJson(json);

  @override
  final int? id;
// 本地主键
  @override
  final int? serverId;
  @override
  final int userId;
  @override
  final String word;
  @override
  final String? definition;
  @override
  final String? contextSentence;
  @override
  final int? articleId;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;
  @override
  @JsonKey()
  final int version;

  @override
  String toString() {
    return 'VocabularyItem(id: $id, serverId: $serverId, userId: $userId, word: $word, definition: $definition, contextSentence: $contextSentence, articleId: $articleId, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VocabularyItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.serverId, serverId) ||
                other.serverId == serverId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.word, word) || other.word == word) &&
            (identical(other.definition, definition) ||
                other.definition == definition) &&
            (identical(other.contextSentence, contextSentence) ||
                other.contextSentence == contextSentence) &&
            (identical(other.articleId, articleId) ||
                other.articleId == articleId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.version, version) || other.version == version));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, serverId, userId, word,
      definition, contextSentence, articleId, createdAt, updatedAt, version);

  /// Create a copy of VocabularyItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VocabularyItemImplCopyWith<_$VocabularyItemImpl> get copyWith =>
      __$$VocabularyItemImplCopyWithImpl<_$VocabularyItemImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$VocabularyItemImplToJson(
      this,
    );
  }
}

abstract class _VocabularyItem implements VocabularyItem {
  const factory _VocabularyItem(
      {final int? id,
      final int? serverId,
      required final int userId,
      required final String word,
      final String? definition,
      final String? contextSentence,
      final int? articleId,
      final DateTime? createdAt,
      final DateTime? updatedAt,
      final int version}) = _$VocabularyItemImpl;

  factory _VocabularyItem.fromJson(Map<String, dynamic> json) =
      _$VocabularyItemImpl.fromJson;

  @override
  int? get id; // 本地主键
  @override
  int? get serverId;
  @override
  int get userId;
  @override
  String get word;
  @override
  String? get definition;
  @override
  String? get contextSentence;
  @override
  int? get articleId;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  int get version;

  /// Create a copy of VocabularyItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VocabularyItemImplCopyWith<_$VocabularyItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
