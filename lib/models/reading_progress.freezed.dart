// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reading_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ReadingProgressEntity _$ReadingProgressEntityFromJson(
    Map<String, dynamic> json) {
  return _ReadingProgressEntity.fromJson(json);
}

/// @nodoc
mixin _$ReadingProgressEntity {
  int? get id => throw _privateConstructorUsedError; // 本地主键
  int? get serverId => throw _privateConstructorUsedError;
  int get userId => throw _privateConstructorUsedError;
  int get articleId => throw _privateConstructorUsedError;
  int get lastPosition => throw _privateConstructorUsedError;
  double get completionRate => throw _privateConstructorUsedError;
  int get totalReadTime => throw _privateConstructorUsedError;
  bool get isCompleted => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  int get version => throw _privateConstructorUsedError;

  /// Serializes this ReadingProgressEntity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ReadingProgressEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReadingProgressEntityCopyWith<ReadingProgressEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReadingProgressEntityCopyWith<$Res> {
  factory $ReadingProgressEntityCopyWith(ReadingProgressEntity value,
          $Res Function(ReadingProgressEntity) then) =
      _$ReadingProgressEntityCopyWithImpl<$Res, ReadingProgressEntity>;
  @useResult
  $Res call(
      {int? id,
      int? serverId,
      int userId,
      int articleId,
      int lastPosition,
      double completionRate,
      int totalReadTime,
      bool isCompleted,
      DateTime? updatedAt,
      int version});
}

/// @nodoc
class _$ReadingProgressEntityCopyWithImpl<$Res,
        $Val extends ReadingProgressEntity>
    implements $ReadingProgressEntityCopyWith<$Res> {
  _$ReadingProgressEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReadingProgressEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? serverId = freezed,
    Object? userId = null,
    Object? articleId = null,
    Object? lastPosition = null,
    Object? completionRate = null,
    Object? totalReadTime = null,
    Object? isCompleted = null,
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
      articleId: null == articleId
          ? _value.articleId
          : articleId // ignore: cast_nullable_to_non_nullable
              as int,
      lastPosition: null == lastPosition
          ? _value.lastPosition
          : lastPosition // ignore: cast_nullable_to_non_nullable
              as int,
      completionRate: null == completionRate
          ? _value.completionRate
          : completionRate // ignore: cast_nullable_to_non_nullable
              as double,
      totalReadTime: null == totalReadTime
          ? _value.totalReadTime
          : totalReadTime // ignore: cast_nullable_to_non_nullable
              as int,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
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
abstract class _$$ReadingProgressEntityImplCopyWith<$Res>
    implements $ReadingProgressEntityCopyWith<$Res> {
  factory _$$ReadingProgressEntityImplCopyWith(
          _$ReadingProgressEntityImpl value,
          $Res Function(_$ReadingProgressEntityImpl) then) =
      __$$ReadingProgressEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int? id,
      int? serverId,
      int userId,
      int articleId,
      int lastPosition,
      double completionRate,
      int totalReadTime,
      bool isCompleted,
      DateTime? updatedAt,
      int version});
}

/// @nodoc
class __$$ReadingProgressEntityImplCopyWithImpl<$Res>
    extends _$ReadingProgressEntityCopyWithImpl<$Res,
        _$ReadingProgressEntityImpl>
    implements _$$ReadingProgressEntityImplCopyWith<$Res> {
  __$$ReadingProgressEntityImplCopyWithImpl(_$ReadingProgressEntityImpl _value,
      $Res Function(_$ReadingProgressEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReadingProgressEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? serverId = freezed,
    Object? userId = null,
    Object? articleId = null,
    Object? lastPosition = null,
    Object? completionRate = null,
    Object? totalReadTime = null,
    Object? isCompleted = null,
    Object? updatedAt = freezed,
    Object? version = null,
  }) {
    return _then(_$ReadingProgressEntityImpl(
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
      articleId: null == articleId
          ? _value.articleId
          : articleId // ignore: cast_nullable_to_non_nullable
              as int,
      lastPosition: null == lastPosition
          ? _value.lastPosition
          : lastPosition // ignore: cast_nullable_to_non_nullable
              as int,
      completionRate: null == completionRate
          ? _value.completionRate
          : completionRate // ignore: cast_nullable_to_non_nullable
              as double,
      totalReadTime: null == totalReadTime
          ? _value.totalReadTime
          : totalReadTime // ignore: cast_nullable_to_non_nullable
              as int,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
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
class _$ReadingProgressEntityImpl implements _ReadingProgressEntity {
  const _$ReadingProgressEntityImpl(
      {this.id,
      this.serverId,
      required this.userId,
      required this.articleId,
      this.lastPosition = 0,
      this.completionRate = 0,
      this.totalReadTime = 0,
      this.isCompleted = false,
      this.updatedAt,
      this.version = 1});

  factory _$ReadingProgressEntityImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReadingProgressEntityImplFromJson(json);

  @override
  final int? id;
// 本地主键
  @override
  final int? serverId;
  @override
  final int userId;
  @override
  final int articleId;
  @override
  @JsonKey()
  final int lastPosition;
  @override
  @JsonKey()
  final double completionRate;
  @override
  @JsonKey()
  final int totalReadTime;
  @override
  @JsonKey()
  final bool isCompleted;
  @override
  final DateTime? updatedAt;
  @override
  @JsonKey()
  final int version;

  @override
  String toString() {
    return 'ReadingProgressEntity(id: $id, serverId: $serverId, userId: $userId, articleId: $articleId, lastPosition: $lastPosition, completionRate: $completionRate, totalReadTime: $totalReadTime, isCompleted: $isCompleted, updatedAt: $updatedAt, version: $version)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReadingProgressEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.serverId, serverId) ||
                other.serverId == serverId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.articleId, articleId) ||
                other.articleId == articleId) &&
            (identical(other.lastPosition, lastPosition) ||
                other.lastPosition == lastPosition) &&
            (identical(other.completionRate, completionRate) ||
                other.completionRate == completionRate) &&
            (identical(other.totalReadTime, totalReadTime) ||
                other.totalReadTime == totalReadTime) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.version, version) || other.version == version));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      serverId,
      userId,
      articleId,
      lastPosition,
      completionRate,
      totalReadTime,
      isCompleted,
      updatedAt,
      version);

  /// Create a copy of ReadingProgressEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReadingProgressEntityImplCopyWith<_$ReadingProgressEntityImpl>
      get copyWith => __$$ReadingProgressEntityImplCopyWithImpl<
          _$ReadingProgressEntityImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReadingProgressEntityImplToJson(
      this,
    );
  }
}

abstract class _ReadingProgressEntity implements ReadingProgressEntity {
  const factory _ReadingProgressEntity(
      {final int? id,
      final int? serverId,
      required final int userId,
      required final int articleId,
      final int lastPosition,
      final double completionRate,
      final int totalReadTime,
      final bool isCompleted,
      final DateTime? updatedAt,
      final int version}) = _$ReadingProgressEntityImpl;

  factory _ReadingProgressEntity.fromJson(Map<String, dynamic> json) =
      _$ReadingProgressEntityImpl.fromJson;

  @override
  int? get id; // 本地主键
  @override
  int? get serverId;
  @override
  int get userId;
  @override
  int get articleId;
  @override
  int get lastPosition;
  @override
  double get completionRate;
  @override
  int get totalReadTime;
  @override
  bool get isCompleted;
  @override
  DateTime? get updatedAt;
  @override
  int get version;

  /// Create a copy of ReadingProgressEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReadingProgressEntityImplCopyWith<_$ReadingProgressEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
