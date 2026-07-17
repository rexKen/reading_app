import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/bloc/app_bloc.dart';
import '../../../app/di/app_dependencies.dart';
import '../../../app/routes/app_routes.dart';

/// 底部导航容器（对应参考项目的 StatefulShellRoute + HomePage）。
///
/// 在 [Scaffold] 上加 [Drawer] 作为侧边栏：
/// 头部显示当前登录用户的头像 + 用户名 + 统计摘要；
/// 底部一个「退出登录」入口（与 AppBar action 风格一致，红色文字 + 退出图标）。
///
/// [scaffoldKey] 暴露给 4 个 tab Pages（articles/vocabulary/favorites/stats）
/// 用来在它们自己的 AppBar 上点击「☰」按钮时调
/// `HomePage.scaffoldKey.currentState?.openDrawer()`。
class HomePage extends StatefulWidget {
  const HomePage({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    final user = context.select((AppBloc b) => b.state.user);

    return Scaffold(
      key: HomePage.scaffoldKey,
      drawer: _AppDrawer(deps: deps, user: user),
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: (index) => widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article),
            label: '文章',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: '生词本',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: '收藏',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: '统计',
          ),
        ],
      ),
    );
  }
}

/// 应用侧边栏：用户信息 + 退出登录。
class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.deps, required this.user});

  final AppDependencies deps;
  final dynamic user; // User?

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final username = (user?.username as String?) ?? 'Guest';
    final userId = (user?.id as int?) ?? 0;
    return Drawer(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 头部：用户头像 + 名字 + id
            Container(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.35),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primary,
                    backgroundImage: const AssetImage('assets/reading.png'),
                    onBackgroundImageError: (_, __) {},
                    child: Text(
                      username.isNotEmpty
                          ? username.substring(0, 1).toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 22,
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          username,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: $userId',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.outline),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 菜单列表：模拟「设置 / 关于 / 退出登录」
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  ListTile(
                    leading: const Icon(Icons.article_outlined),
                    title: const Text('阅读文章'),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.go(AppRoutes.articles);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('生词本'),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.go(AppRoutes.vocabulary);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.favorite_border),
                    title: const Text('收藏'),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.go(AppRoutes.favorites);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.insights_outlined),
                    title: const Text('学习统计'),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.go(AppRoutes.stats);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.logout,
                        color: theme.colorScheme.error),
                    title: Text('退出登录',
                        style: TextStyle(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w600)),
                    onTap: () => _confirmLogout(context),
                  ),
                ],
              ),
            ),

            // 底部版本号（用 AssetImage reading.png 头图）
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Reading App v1.0.0',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.outline),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 二次确认后 logout（避免误触）
  void _confirmLogout(BuildContext context) {
    final bloc = context.read<AppBloc>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出登录？'),
        content: const Text('本地未同步的数据将保留，下次登录后可继续同步。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop(); // close drawer
              bloc.add(const AppLogoutRequested());
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }
}
