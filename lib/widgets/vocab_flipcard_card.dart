import 'package:flutter/material.dart';

/// Flipcard 单词卡片（脚手架生成）。
///
/// 用于生词本展示。支持「列表卡片」/「网格卡片」两种风格。
/// 用法：
/// ```dart
/// VocabFlipcardCard(
///   word: 'algorithm',
///   definition: 'A step-by-step procedure for solving a problem.',
///   onTap: () => print('tapped'),
/// )
/// ```
class VocabFlipcardCard extends StatelessWidget {
  const VocabFlipcardCard({
    super.key,
    required this.word,
    this.definition,
    this.contextSentence,
    this.onTap,
    this.compact = false,
  });

  final String word;
  final String? definition;
  final String? contextSentence;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompact(context);
    }
    return _buildFull(context);
  }

  Widget _buildCompact(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            word,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _buildFull(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                word,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600),
              ),
              if (definition != null && definition!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(definition!,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
              ],
              if (contextSentence != null && contextSentence!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text('「$contextSentence」',
                    style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                        fontStyle: FontStyle.italic)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
