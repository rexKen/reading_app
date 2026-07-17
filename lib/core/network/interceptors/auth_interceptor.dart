import 'package:dio/dio.dart';

import '../api_config.dart';
import '../token_store.dart';

/// 鉴权拦截器：
/// 1. 为非公开接口自动附加 `Authorization: Bearer <access_token>`。
/// 2. 遇到 401 时调用 AuthInterceptor 提供的刷新回调换取新 token 并重放原请求。
///
/// 刷新逻辑与具体 API 解耦：`onRefresh` 由外部注入（持有 ApiService 的引用）。
typedef RefreshTokenFunc = Future<bool> Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStore tokenStore,
    required RefreshTokenFunc onRefresh,
    this.onSessionExpired,
  })  : _tokenStore = tokenStore,
        _onRefresh = onRefresh;

  final TokenStore _tokenStore;
  final RefreshTokenFunc _onRefresh;
  /// refresh 失败 / token 完全失效时回调（用于通知 AppBloc 切到未登录态并跳 /login）
  final void Function()? onSessionExpired;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isPublic =
        ApiConfig.publicPaths.any((p) => options.path.startsWith(p));
    if (!isPublic) {
      final token = await _tokenStore.readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final isUnauthorized = response?.statusCode == 401;
    final alreadyRetried = err.requestOptions.extra['__retried__'] == true;
    final isRefreshCall =
        err.requestOptions.path.contains('/api/auth/refresh');

    if (!isUnauthorized || alreadyRetried || isRefreshCall) {
      return handler.next(err);
    }

    final ok = await _onRefresh();
    if (!ok) {
      await _tokenStore.clear();
      onSessionExpired?.call();
      return handler.next(err);
    }

    // 重放原请求，并附带新 token
    final newToken = await _tokenStore.readAccessToken();
    if (newToken == null) {
      return handler.next(err);
    }

    final options = err.requestOptions
      ..extra['__retried__'] = true
      ..headers['Authorization'] = 'Bearer $newToken';

    try {
      // 用独立 Dio 重放，避免拦截器递归
      final retryDio = Dio(BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        contentType: 'application/json',
      ));
      final cloneResponse = await retryDio.fetch<dynamic>(options);
      return handler.resolve(cloneResponse);
    } catch (e) {
      return handler.next(err);
    }
  }
}
