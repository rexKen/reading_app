import 'dart:async';

import 'package:drift/drift.dart' show Value;

import '../core/database/app_database.dart';
import '../core/database/daos/user_dao.dart';
import '../core/network/api_service.dart';
import '../core/network/dto/api_response.dart';
import '../core/network/dto/auth_dto.dart';
import '../core/network/token_store.dart';
import '../models/user.dart';

/// 鉴权异常。
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// 鉴权仓储：串联 API、本地 users 表、token 存储，并对外暴露登录态流。
class AuthRepository {
  AuthRepository({
    required ApiService api,
    required UserDao userDao,
    required TokenStore tokenStore,
  })  : _api = api,
        _userDao = userDao,
        _tokenStore = tokenStore;

  final ApiService _api;
  final UserDao _userDao;
  final TokenStore _tokenStore;

  final _controller = StreamController<User?>.broadcast();
  User? _currentUser;

  /// 登录态流：null 表示未登录。
  Stream<User?> get user => _controller.stream;

  User? get currentUser => _currentUser;

  /// 启动时恢复会话：本地有 token 且有用户记录即视为已登录。
  Future<void> bootstrap() async {
    final token = await _tokenStore.readAccessToken();
    if (token == null || token.isEmpty) {
      _emit(null);
      return;
    }
    final local = await _userDao.currentUser();
    if (local == null) {
      _emit(null);
      return;
    }
    _emit(User(
      id: local.id,
      username: local.username,
      createdAt: local.createdAt,
      updatedAt: local.updatedAt,
    ));
  }

  Future<User> login(String username, String password) async {
    final resp =
        await _api.login(AuthRequest(username: username, password: password));
    return _handleTokenResponse(resp, fallbackUsername: username);
  }

  Future<User> register(String username, String password) async {
    final resp = await _api
        .register(AuthRequest(username: username, password: password));
    return _handleTokenResponse(resp, fallbackUsername: username);
  }

  Future<void> logout() async {
    await _tokenStore.clear();
    await _userDao.clear();
    _emit(null);
  }

  // ---- 内部 ----

  Future<User> _handleTokenResponse(
    ApiResponse<TokenData> resp, {
    required String fallbackUsername,
  }) async {
    if (!resp.isSuccess || resp.data == null) {
      throw AuthException(resp.msg.isEmpty ? '登录失败' : resp.msg);
    }
    final token = resp.data!;
    await _tokenStore.saveTokens(
      accessToken: token.accessToken,
      refreshToken: token.refreshToken,
    );
    final user = token.user ??
        User(id: 0, username: fallbackUsername); // 兜底：服务端未回传用户
    await _userDao.saveUser(
      UsersCompanion.insert(
        id: Value(user.id),
        username: user.username,
        createdAt: Value(user.createdAt ?? DateTime.now()),
        updatedAt: Value(user.updatedAt ?? DateTime.now()),
      ),
    );
    _emit(user);
    return user;
  }

  void _emit(User? user) {
    _currentUser = user;
    _controller.add(user);
  }

  Future<void> dispose() => _controller.close();
}
