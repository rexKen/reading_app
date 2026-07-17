import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/app_dependencies.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/article.dart';
import '../../../repositories/article_repository.dart';
import '../../home/view/home_page.dart';
import '../bloc/articles_bloc.dart';
import '../widgets/article_filter_bar.dart';
import '../widgets/article_card.dart';

/// 文章列表页。
///
/// 构造时从 [RepositoryProvider] 拿 [ArticleRepository]，创建 [ArticlesBloc]。
class ArticlesPage extends StatelessWidget {
  const ArticlesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => ArticlesBloc(
        repository: ctx.read<ArticleRepository>(),
        syncEngine: ctx.read<AppDependencies>().syncEngine,
      ),
      child: const _ArticlesView(),
    );
  }
}

class _ArticlesView extends StatelessWidget {
  const _ArticlesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: '菜单',
          onPressed: () => HomePage.scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('英语阅读'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                context.read<ArticlesBloc>().add(const ArticlesRefreshed()),
          ),
        ],
      ),
      body: Column(
        children: [
          const ArticleFilterBar(),
          Expanded(
            child: BlocConsumer<ArticlesBloc, ArticlesState>(
              listenWhen: (p, n) => p.refreshStatus != n.refreshStatus,
              listener: (context, state) {
                if (state.hasError && state.error != null) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(state.error!)));
                }
              },
              builder: (context, state) {
                if (state.articles.isEmpty && state.isRefreshing) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      context
                          .read<ArticlesBloc>()
                          .add(const ArticlesRefreshed());
                      await Future<void>.delayed(
                          const Duration(milliseconds: 600));
                    },
                    child: ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Column(
                            children: [
                              Icon(Icons.menu_book_outlined, size: 64),
                              SizedBox(height: 12),
                              Text('暂无已下载文章，下拉刷新试试'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    context
                        .read<ArticlesBloc>()
                        .add(const ArticlesRefreshed());
                    await Future<void>.delayed(
                        const Duration(milliseconds: 600));
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scroll) {
                      final max = scroll.metrics.maxScrollExtent;
                      final cur = scroll.metrics.pixels;
                      // 距离底部 < 200px 时触发 loadMore
                      if (max > 0 && max - cur < 200) {
                        final bloc = context.read<ArticlesBloc>();
                        if (!bloc.state.isLoadingMore && bloc.state.hasMore) {
                          bloc.add(const ArticlesLoadMore());
                        }
                      }
                      return false;
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: state.articles.length + 1,
                      itemBuilder: (ctx, i) {
                        if (i == state.articles.length) {
                          // 底部状态条
                          return _buildFooter(context, state);
                        }
                        return ArticleCard(
                          article: state.articles[i],
                          onTap: () => context.push(
                            AppRoutes.articleDetailPath(state.articles[i].id),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 文章列表底部状态条
  Widget _buildFooter(BuildContext context, ArticlesState state) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8),
              Text('加载更多…'),
            ],
          ),
        ),
      );
    }
    if (!state.hasMore && state.articles.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            '已显示全部 ${state.articles.length} 篇',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}
