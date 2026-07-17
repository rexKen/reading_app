import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di/app_dependencies.dart';
import '../../home/view/home_page.dart';
import '../cubit/stats_cubit.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return BlocProvider(
      create: (_) => StatsCubit(repo: deps.statsRepository)..load(),
      child: const _StatsView(),
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView();

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}秒';
    final m = seconds ~/ 60;
    if (m < 60) return '$m分钟';
    final h = m ~/ 60;
    final mm = m % 60;
    return '${h}小时$mm分';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: '菜单',
          onPressed: () => HomePage.scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('统计'),
      ),
      body: BlocBuilder<StatsCubit, StatsState>(
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = state.summary;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    _StatCard(
                      icon: Icons.schedule,
                      label: '累计阅读',
                      value: _formatDuration(s.totalReadTime),
                      color: Colors.blue,
                    ),
                    _StatCard(
                      icon: Icons.check_circle_outline,
                      label: '完成篇数',
                      value: '${s.completedCount}',
                      color: Colors.green,
                    ),
                    _StatCard(
                      icon: Icons.local_fire_department,
                      label: '连续打卡',
                      value: '${s.streakDays} 天',
                      color: Colors.orange,
                    ),
                    _StatCard(
                      icon: Icons.book_outlined,
                      label: '词汇量',
                      value: '${s.vocabularyCount}',
                      color: Colors.purple,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (state.error != null)
                  Text(
                    '远端统计失败，已使用本地数据：${state.error}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                const Spacer(),
                Text(
                  '提示：阅读统计来源于本地数据库 + 远端 /api/stats。\n如网络异常，App 将使用本地累计数据展示。',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
