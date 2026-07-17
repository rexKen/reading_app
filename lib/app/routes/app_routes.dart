/// 路由路径常量。
class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';

  static const String articles = '/articles';
  static const String vocabulary = '/vocabulary';
  static const String favorites = '/favorites';
  static const String stats = '/stats';

  /// 文章详情，形如 /articles/123
  static const String articleDetail = '/articles/:id';

  static String articleDetailPath(int id) => '/articles/$id';
}
