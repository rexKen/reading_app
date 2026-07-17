import 'package:json_annotation/json_annotation.dart';

import '../../../models/user.dart';

part 'auth_dto.g.dart';

/// 注册 / 登录请求体。
@JsonSerializable()
class AuthRequest {
  const AuthRequest({required this.username, required this.password});

  final String username;
  final String password;

  factory AuthRequest.fromJson(Map<String, dynamic> json) =>
      _$AuthRequestFromJson(json);
  Map<String, dynamic> toJson() => _$AuthRequestToJson(this);
}

/// 刷新 token 请求体。
@JsonSerializable()
class RefreshRequest {
  const RefreshRequest({required this.refreshToken});

  final String refreshToken;

  factory RefreshRequest.fromJson(Map<String, dynamic> json) =>
      _$RefreshRequestFromJson(json);
  Map<String, dynamic> toJson() => _$RefreshRequestToJson(this);
}

/// 登录 / 刷新返回的 token 数据。
@JsonSerializable()
class TokenData {
  const TokenData({
    required this.accessToken,
    required this.refreshToken,
    this.tokenType = 'bearer',
    this.expiresIn = 0,
    this.user,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;

  /// 登录时一并返回用户信息（刷新时可为空）。
  final User? user;

  factory TokenData.fromJson(Map<String, dynamic> json) =>
      _$TokenDataFromJson(json);
  Map<String, dynamic> toJson() => _$TokenDataToJson(this);
}
