import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di/app_dependencies.dart';
import '../../home/view/home_page.dart';
import '../cubit/vocabulary_cubit.dart';

class VocabularyPage extends StatelessWidget {
  const VocabularyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    final userId = deps.authRepository.currentUser?.id ?? 0;
    return BlocProvider(
      create: (_) => VocabularyCubit(
        repo: deps.vocabularyRepository,
        userId: userId,
      ),
      child: const _VocabularyView(),
    );
  }
}

class _VocabularyView extends StatelessWidget {
  const _VocabularyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: '菜单',
          onPressed: () => HomePage.scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text('生词本'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<VocabularyCubit, VocabularyState>(
        listenWhen: (p, n) => p.message != n.message && n.message != null,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
          context.read<VocabularyCubit>().clearMessage();
        },
        builder: (context, state) {
          if (state.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book_outlined, size: 72, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('还没有生词，去文章里长按单词添加吧'),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: state.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final v = state.items[i];
              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              v.word,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            iconSize: 20,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                context.read<VocabularyCubit>().remove(v.id!),
                          ),
                        ],
                      ),
                      if (v.definition != null && v.definition!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            v.definition!,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ),
                      if (v.contextSentence != null &&
                          v.contextSentence!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '「${v.contextSentence}」',
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('手动添加生词'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: '单词'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                context.read<VocabularyCubit>().addWord(word: ctrl.text);
                Navigator.pop(ctx);
              },
              child: const Text('添加'),
            ),
          ],
        );
      },
    );
  }
}
