import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

/// 用户领域模型。
///
/// Dart 字段用驼峰，JSON 序列化时自动转 snake_case（见 build.yaml），
/// 与后端 `users` 表字段对齐。
@freezed
class User with _$User {
  const factory User({
    required int id,
    required String username,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
