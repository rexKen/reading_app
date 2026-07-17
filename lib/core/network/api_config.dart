/// 网络层配置。
///
/// [baseUrl] 默认指向 Android 模拟器访问宿主机的地址 `10.0.2.2`。
/// **真机调试**：把电脑和手机连同一 WiFi，把 baseUrl 改成电脑局域网 IP，
/// 或用 `adb reverse tcp:8089 tcp:8089` 后用 `http://127.0.0.1:8089`。
///
/// ⚠️ 启动 uvicorn 时也要用同一个端口（默认 8000 被 qmbrowser 占用）。
class ApiConfig {
  const ApiConfig._();

  /// 手机连电脑热点（192.168.137.x）时，电脑的 IP 是 192.168.137.1
  static const String _defaultBaseUrl = 'http://192.168.137.1:8089';

  // 备选：
  // - adb reverse 方案：http://127.0.0.1:8089（不靠谱，常断）
  // - 模拟器：http://10.0.2.2:8089
  // - 以太网直连：http://192.168.107.156:8089

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultBaseUrl,
  );

  /// 连接 / 接收超时
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// 无需携带 token 的公开接口前缀
  static const List<String> publicPaths = [
    '/api/auth/login',
    '/api/auth/register',
    '/api/auth/refresh',
  ];
}
