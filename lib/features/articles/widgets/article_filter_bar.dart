import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../bloc/articles_bloc.dart';

/// 文章列表顶部筛选栏：分类与难度（可空选/全选）。
class ArticleFilterBar extends StatefulWidget {
  const ArticleFilterBar({super.key});

  @override
  State<ArticleFilterBar> createState() => _ArticleFilterBarState();
}

class _ArticleFilterBarState extends State<ArticleFilterBar> {
  String? _category;
  String? _difficulty;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 分类
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _chip(
                  label: '全部',
                  selected: _category == null,
                  onTap: () => _emit(category: ''),
                ),
                ...ArticleCategory.values.map(
                  (c) => _chip(
                    label: ArticleCategory.label(c),
                    selected: _category == c,
                    onTap: () => _emit(category: c),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 难度
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _chip(
                  label: '全部难度',
                  selected: _difficulty == null,
                  onTap: () => _emit(difficulty: ''),
                ),
                ...ArticleDifficulty.values.map(
                  (d) => _chip(
                    label: ArticleDifficulty.label(d),
                    selected: _difficulty == d,
                    onTap: () => _emit(difficulty: d),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }

  void _emit({String? category, String? difficulty}) {
    setState(() {
      if (category != null) _category = category.isEmpty ? null : category;
      if (difficulty != null) _difficulty = difficulty.isEmpty ? null : difficulty;
    });
    context.read<ArticlesBloc>().add(
          ArticlesFilterChanged(
            category: _category,
            difficulty: _difficulty,
          ),
        );
  }
}
