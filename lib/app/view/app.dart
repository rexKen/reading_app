import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/network/api_service.dart';
import '../../core/sync/sync_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/article_repository.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/favorite_repository.dart';
import '../../repositories/reading_progress_repository.dart';
import '../../repositories/stats_repository.dart';
import '../../repositories/vocabulary_repository.dart';
import '../bloc/app_bloc.dart';
import '../di/app_dependencies.dart';
import '../routes/app_router.dart';

/// 应用根组件：注入依赖、创建全局 AppBloc、配置带鉴权重定向的路由。
class App extends StatefulWidget {
  const App({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AppBloc _appBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _appBloc = AppBloc(
      authRepository: widget.dependencies.authRepository,
      dependencies: widget.dependencies,
    );
    _router = createRouter(_appBloc);
    // 注：AppDependencies.create() 在别处被调用；这里 _appBloc 只是绑定现有 deps
  }

  @override
  void dispose() {
    _appBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;
    return MultiRepositoryProvider(
      providers: [
        // AppDependencies 本身也要注册，下层 page 才能 context.read<AppDependencies>()
        RepositoryProvider<AppDependencies>.value(value: deps),
        RepositoryProvider<AppDatabase>.value(value: deps.database),
        RepositoryProvider<ApiService>.value(value: deps.api),
        RepositoryProvider<AuthRepository>.value(value: deps.authRepository),
        RepositoryProvider<ArticleRepository>.value(value: deps.articleRepository),
        RepositoryProvider<ReadingProgressRepository>.value(
            value: deps.readingProgressRepository),
        RepositoryProvider<VocabularyRepository>.value(
            value: deps.vocabularyRepository),
        RepositoryProvider<FavoriteRepository>.value(
            value: deps.favoriteRepository),
        RepositoryProvider<StatsRepository>.value(value: deps.statsRepository),
        RepositoryProvider<SyncEngine>.value(value: deps.syncEngine),
      ],
      child: BlocProvider<AppBloc>.value(
        value: _appBloc,
        child: MaterialApp.router(
          title: '英语阅读学习',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
