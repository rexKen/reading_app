import 'package:bloc/bloc.dart';

import '../../../models/essay.dart';
import '../../../repositories/essay_repository.dart';
import 'essay_state.dart';

/// Essay 业务逻辑（脚手架生成）。
class EssayCubit extends Cubit<EssayState> {
  EssayCubit({required EssayRepository repository})
      : _repo = repository,
        super(const EssayState());

  final EssayRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final items = await _repo.list();
      emit(state.copyWith(loading: false, items: items));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}
