import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/articles/view/articles_page.dart';
import '../../features/articles/view/article_detail_page.dart';
import '../../features/auth/view/login_page.dart';
import '../../features/auth/view/register_page.dart';
import '../../features/favorites/view/favorites_page.dart';
import '../../features/home/view/home_page.dart';
import '../../features/splash/view/splash_page.dart';
import '../../features/stats/view/stats_page.dart';
import '../../features/vocabulary/view/vocabulary_page.dart';
import '../bloc/app_bloc.dart';
import 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// 根据全局登录态构建带鉴权重定向的路由。
GoRouter createRouter(AppBloc appBloc) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: _GoRouterRefreshStream(appBloc.stream),
    redirect: (context, state) {
      final status = appBloc.state.status;
      final loc = state.matchedLocation;
      final atSplash = loc == '/splash';
      final atAuth = loc == AppRoutes.login || loc == AppRoutes.register;

      // 会话恢复中：停留在 splash
      if (status == AppStatus.unknown) {
        return atSplash ? null : '/splash';
      }
      // 未登录：只允许登录/注册页
      if (status == AppStatus.unauthenticated) {
        return atAuth ? null : AppRoutes.login;
      }
      // 已登录：从 splash/登录页跳到主界面
      if (atSplash || atAuth) return AppRoutes.articles;
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) =>
            HomePage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.articles,
                builder: (_, __) => const ArticlesPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (ctx, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return ArticleDetailPage(articleId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.vocabulary,
                builder: (_, __) => const VocabularyPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                builder: (_, __) => const FavoritesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.stats,
                builder: (_, __) => const StatsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// 将 Bloc 的 Stream 适配为 go_router 的 refreshListenable。
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (_) => notifyListeners(),
        );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
