import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'api_service.dart';
import 'dto/auth_dto.dart';
import 'interceptors/auth_interceptor.dart';
import 'token_store.dart';

import 'api_config.dart' as api_cfg;

/// 构建配置好的 [Dio] 与 [ApiService]。
///
/// 在 bootstrap 中调用一次，注入 [TokenStore]（鉴权模块提供的实现）。
class DioClient {
  DioClient(this._tokenStore) {
    _dio = Dio(
      BaseOptions(
        baseUrl: api_cfg.ApiConfig.baseUrl,
        connectTimeout: api_cfg.ApiConfig.connectTimeout,
        receiveTimeout: api_cfg.ApiConfig.receiveTimeout,
        contentType: 'application/json',
        // 4xx/5xx 都抛 DioException，让 AuthInterceptor.onError 触发 401 refresh
        // 之前写 status < 500 会把 401 当成成功响应返回，导致 auth 拦截器永远不跑
        validateStatus: (status) => status != null && status >= 200 && status < 400,
      ),
    );

    _api = ApiService(_dio);

    _dio.interceptors.add(
      AuthInterceptor(
        tokenStore: _tokenStore,
        onRefresh: () async {
          final refreshToken = await _tokenStore.readRefreshToken();
          if (refreshToken == null || refreshToken.isEmpty) return false;
          try {
            final resp = await _api.refresh(
              RefreshRequest(refreshToken: refreshToken),
            );
            if (!resp.isSuccess || resp.data == null) return false;
            await _tokenStore.saveTokens(
              accessToken: resp.data!.accessToken,
              refreshToken: resp.data!.refreshToken,
            );
            return true;
          } catch (_) {
            return false;
          }
        },
        onSessionExpired: () {
          // 401 refresh 失败 → 清 token + 通知 AppBloc logout → 路由跳 /login
          _onSessionExpired?.call();
        },
      ),
    );
    // 调试期日志压主线程会让输入卡顿。默认关闭，需要时传 --dart-define=DIO_LOG=true。
    const enableDioLogger =
        bool.fromEnvironment('DIO_LOG', defaultValue: false);
    if (enableDioLogger) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: false,
          requestBody: true,
          responseBody: false,
          compact: true,
        ),
      );
    }
  }

  final TokenStore _tokenStore;
  late final Dio _dio;
  late final ApiService _api;

  // 401 refresh 失败时由 AuthInterceptor 触发，外部注入实现
  void Function()? _onSessionExpired;

  /// 注入 session 失效回调（由 AppDependencies.create() 调用）
  set onSessionExpired(void Function()? cb) => _onSessionExpired = cb;

  Dio get dio => _dio;

  ApiService get api => _api;
}
