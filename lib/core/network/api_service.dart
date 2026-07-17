import 'package:dio/dio.dart';

import '../../models/article.dart';
import '../../models/stats_summary.dart';
import 'dto/api_response.dart';
import 'dto/article_dto.dart';
import 'dto/auth_dto.dart';
import 'dto/sync_dto.dart';

/// 后端 REST API 客户端（纯 dio 实现，避免 retrofit_generator 的版本陷阱）。
///
/// 每个方法：
/// 1. 调 HTTP
/// 2. 解析为 `ApiResponse<T>`：
///    - 成功：{status:200, msg, data:<T>}
///
/// 401 由 `AuthInterceptor` 统一处理（自动刷新重放）。
class ApiService {
  ApiService(this._dio);

  final Dio _dio;

  // ---------------- 认证模块 ----------------

  Future<ApiResponse<TokenData>> register(AuthRequest body) async {
    final raw = await _dio.post<dynamic>('/api/auth/register', data: body.toJson());
    return _parse(raw.data, TokenData.fromJson);
  }

  Future<ApiResponse<TokenData>> login(AuthRequest body) async {
    final raw = await _dio.post<dynamic>('/api/auth/login', data: body.toJson());
    return _parse(raw.data, TokenData.fromJson);
  }

  Future<ApiResponse<TokenData>> refresh(RefreshRequest body) async {
    final raw =
        await _dio.post<dynamic>('/api/auth/refresh', data: body.toJson());
    return _parse(raw.data, TokenData.fromJson);
  }

  // ---------------- 文章模块 ----------------

  Future<ApiResponse<ArticleListData>> getArticles({
    String? category,
    String? difficulty,
    String? search,
    int page = 1,
    int pageSize = 20,
  }) {
    return _get<ArticleListData>(
      '/api/articles',
      query: {
        if (category != null && category.isNotEmpty) 'category': category,
        if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'page_size': pageSize,
      },
      parser: ArticleListData.fromJson,
    );
  }

  Future<ApiResponse<Article>> getArticle(int id) async {
    final raw = await _dio.get<dynamic>('/api/articles/$id');
    return _parse(raw.data, Article.fromJson);
  }

  Future<ApiResponse<Article>> downloadArticle(int id) async {
    final raw = await _dio.post<dynamic>('/api/articles/$id/download');
    return _parse(raw.data, Article.fromJson);
  }

  // ---------------- 同步模块 ----------------

  Future<ApiResponse<SyncPushResult>> syncPush(SyncPushRequest body) {
    final raw = _dio.post<dynamic>('/api/sync/push', data: body.toJson());
    return _parseFromFuture(raw, SyncPushResult.fromJson);
  }

  Future<ApiResponse<SyncPullResult>> syncPull(SyncPullRequest body) {
    final raw = _dio.post<dynamic>('/api/sync/pull', data: body.toJson());
    return _parseFromFuture(raw, SyncPullResult.fromJson);
  }

  // ---------------- 学习数据 ----------------

  Future<ApiResponse<StatsSummary>> getStats() async {
    final raw = await _dio.get<dynamic>('/api/stats');
    return _parse(raw.data, StatsSummary.fromJson);
  }

  // ---------------- 内部：统一解析 ----------------

  Future<ApiResponse<T>> _get<T>(
    String path, {
    required Map<String, dynamic> query,
    required T Function(Map<String, dynamic>) parser,
  }) async {
    final raw = await _dio.get<dynamic>(
      path,
      queryParameters: query,
    );
    return _parse(raw.data, parser);
  }

  /// 等待 Response 后再解析（用于 POST 后保留泛型推导）。
  Future<ApiResponse<T>> _parseFromFuture<T>(
    Future<Response<dynamic>> future,
    T Function(Map<String, dynamic>) parser,
  ) async {
    final raw = await future;
    return _parse(raw.data, parser);
  }

  ApiResponse<T> _parse<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) parser,
  ) {
    if (raw is! Map<String, dynamic>) {
      return ApiResponse<T>(
        status: -1,
        msg: 'Invalid response envelope',
      );
    }
    final status = raw['status'] as int? ?? -1;
    final msg = raw['msg'] as String? ?? '';
    final dataRaw = raw['data'];
    T? data;
    if (dataRaw is Map<String, dynamic>) {
      data = parser(dataRaw);
    } else if (dataRaw is T) {
      data = dataRaw;
    }
    return ApiResponse<T>(status: status, msg: msg, data: data);
  }
}
