/// Token 存取抽象接口。
///
/// 网络层（拦截器）依赖此接口读取/刷新 token；
/// 具体实现（基于 flutter_secure_storage）在鉴权模块提供，避免网络层与存储实现耦合。
abstract class TokenStore {
  Future<String?> readAccessToken();

  Future<String?> readRefreshToken();

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });

  Future<void> clear();
}
