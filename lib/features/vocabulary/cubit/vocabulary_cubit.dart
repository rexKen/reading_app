import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../models/vocabulary_item.dart';
import '../../../repositories/vocabulary_repository.dart';

part 'vocabulary_state.dart';

/// 生词本列表 Cubit + 增删逻辑。
class VocabularyCubit extends Cubit<VocabularyState> {
  VocabularyCubit({
    required VocabularyRepository repo,
    required this.userId,
  })  : _repo = repo,
        super(const VocabularyState()) {
    _sub = _repo.watchAll(userId).listen((items) {
      emit(state.copyWith(items: items));
    });
  }

  final VocabularyRepository _repo;
  final int userId;
  late final StreamSubscription<List<VocabularyItem>> _sub;

  Future<void> addWord({
    required String word,
    String? contextSentence,
    int? articleId,
  }) async {
    if (word.trim().isEmpty) return;
    final exists = await _repo.exists(userId, word.trim());
    if (exists) {
      emit(state.copyWith(message: '单词已在生词本中'));
      return;
    }
    await _repo.addWord(
      userId: userId,
      word: word.trim(),
      contextSentence: contextSentence,
      articleId: articleId,
    );
    emit(state.copyWith(message: '已添加：${word.trim()}'));
  }

  Future<void> remove(int localId) async {
    await _repo.removeWord(localId);
    emit(state.copyWith(message: '已删除'));
  }

  void clearMessage() => emit(state.copyWith(message: null));

  @override
  Future<void> close() async {
    await _sub.cancel();
    return super.close();
  }
}
