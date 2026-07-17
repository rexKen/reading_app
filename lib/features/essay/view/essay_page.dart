import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubit/essay_cubit.dart';
import '../cubit/essay_state.dart';

/// Essay 列表/详情页（脚手架生成）。
class EssayPage extends StatelessWidget {
  const EssayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EssayCubit()..load(),
      child: const _EssayView(),
    );
  }
}

class _EssayView extends StatelessWidget {
  const _EssayView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Essay')),
      body: BlocBuilder<EssayCubit, EssayState>(
        builder: (_, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null) {
            return Center(child: Text('Error: ${state.error}'));
          }
          if (state.items.isEmpty) {
            return const Center(child: Text('No items'));
          }
          return ListView.builder(
            itemCount: state.items.length,
            itemBuilder: (_, i) {
              final item = state.items[i];
              return ListTile(
                title: Text('Item #${item.id}'),
                subtitle: Text(item.title),
                onTap: () => context.push('/essays/${item.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
