// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stats_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

StatsSummary _$StatsSummaryFromJson(Map<String, dynamic> json) {
  return _StatsSummary.fromJson(json);
}

/// @nodoc
mixin _$StatsSummary {
  /// 累计阅读总时长（秒）
  int get totalReadTime => throw _privateConstructorUsedError;

  /// 已完成文章篇数
  int get completedCount => throw _privateConstructorUsedError;

  /// 连续打卡天数
  int get streakDays => throw _privateConstructorUsedError;

  /// 词汇量（生词本条数）
  int get vocabularyCount => throw _privateConstructorUsedError;

  /// Serializes this StatsSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StatsSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StatsSummaryCopyWith<StatsSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StatsSummaryCopyWith<$Res> {
  factory $StatsSummaryCopyWith(
          StatsSummary value, $Res Function(StatsSummary) then) =
      _$StatsSummaryCopyWithImpl<$Res, StatsSummary>;
  @useResult
  $Res call(
      {int totalReadTime,
      int completedCount,
      int streakDays,
      int vocabularyCount});
}

/// @nodoc
class _$StatsSummaryCopyWithImpl<$Res, $Val extends StatsSummary>
    implements $StatsSummaryCopyWith<$Res> {
  _$StatsSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StatsSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalReadTime = null,
    Object? completedCount = null,
    Object? streakDays = null,
    Object? vocabularyCount = null,
  }) {
    return _then(_value.copyWith(
      totalReadTime: null == totalReadTime
          ? _value.totalReadTime
          : totalReadTime // ignore: cast_nullable_to_non_nullable
              as int,
      completedCount: null == completedCount
          ? _value.completedCount
          : completedCount // ignore: cast_nullable_to_non_nullable
              as int,
      streakDays: null == streakDays
          ? _value.streakDays
          : streakDays // ignore: cast_nullable_to_non_nullable
              as int,
      vocabularyCount: null == vocabularyCount
          ? _value.vocabularyCount
          : vocabularyCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$StatsSummaryImplCopyWith<$Res>
    implements $StatsSummaryCopyWith<$Res> {
  factory _$$StatsSummaryImplCopyWith(
          _$StatsSummaryImpl value, $Res Function(_$StatsSummaryImpl) then) =
      __$$StatsSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int totalReadTime,
      int completedCount,
      int streakDays,
      int vocabularyCount});
}

/// @nodoc
class __$$StatsSummaryImplCopyWithImpl<$Res>
    extends _$StatsSummaryCopyWithImpl<$Res, _$StatsSummaryImpl>
    implements _$$StatsSummaryImplCopyWith<$Res> {
  __$$StatsSummaryImplCopyWithImpl(
      _$StatsSummaryImpl _value, $Res Function(_$StatsSummaryImpl) _then)
      : super(_value, _then);

  /// Create a copy of StatsSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalReadTime = null,
    Object? completedCount = null,
    Object? streakDays = null,
    Object? vocabularyCount = null,
  }) {
    return _then(_$StatsSummaryImpl(
      totalReadTime: null == totalReadTime
          ? _value.totalReadTime
          : totalReadTime // ignore: cast_nullable_to_non_nullable
              as int,
      completedCount: null == completedCount
          ? _value.completedCount
          : completedCount // ignore: cast_nullable_to_non_nullable
              as int,
      streakDays: null == streakDays
          ? _value.streakDays
          : streakDays // ignore: cast_nullable_to_non_nullable
              as int,
      vocabularyCount: null == vocabularyCount
          ? _value.vocabularyCount
          : vocabularyCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$StatsSummaryImpl implements _StatsSummary {
  const _$StatsSummaryImpl(
      {this.totalReadTime = 0,
      this.completedCount = 0,
      this.streakDays = 0,
      this.vocabularyCount = 0});

  factory _$StatsSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$StatsSummaryImplFromJson(json);

  /// 累计阅读总时长（秒）
  @override
  @JsonKey()
  final int totalReadTime;

  /// 已完成文章篇数
  @override
  @JsonKey()
  final int completedCount;

  /// 连续打卡天数
  @override
  @JsonKey()
  final int streakDays;

  /// 词汇量（生词本条数）
  @override
  @JsonKey()
  final int vocabularyCount;

  @override
  String toString() {
    return 'StatsSummary(totalReadTime: $totalReadTime, completedCount: $completedCount, streakDays: $streakDays, vocabularyCount: $vocabularyCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StatsSummaryImpl &&
            (identical(other.totalReadTime, totalReadTime) ||
                other.totalReadTime == totalReadTime) &&
            (identical(other.completedCount, completedCount) ||
                other.completedCount == completedCount) &&
            (identical(other.streakDays, streakDays) ||
                other.streakDays == streakDays) &&
            (identical(other.vocabularyCount, vocabularyCount) ||
                other.vocabularyCount == vocabularyCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, totalReadTime, completedCount, streakDays, vocabularyCount);

  /// Create a copy of StatsSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StatsSummaryImplCopyWith<_$StatsSummaryImpl> get copyWith =>
      __$$StatsSummaryImplCopyWithImpl<_$StatsSummaryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StatsSummaryImplToJson(
      this,
    );
  }
}

abstract class _StatsSummary implements StatsSummary {
  const factory _StatsSummary(
      {final int totalReadTime,
      final int completedCount,
      final int streakDays,
      final int vocabularyCount}) = _$StatsSummaryImpl;

  factory _StatsSummary.fromJson(Map<String, dynamic> json) =
      _$StatsSummaryImpl.fromJson;

  /// 累计阅读总时长（秒）
  @override
  int get totalReadTime;

  /// 已完成文章篇数
  @override
  int get completedCount;

  /// 连续打卡天数
  @override
  int get streakDays;

  /// 词汇量（生词本条数）
  @override
  int get vocabularyCount;

  /// Create a copy of StatsSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StatsSummaryImplCopyWith<_$StatsSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
