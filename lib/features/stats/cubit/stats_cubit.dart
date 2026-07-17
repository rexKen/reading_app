import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../models/stats_summary.dart';
import '../../../repositories/stats_repository.dart';

part 'stats_state.dart';

/// 统计页 Cubit：远端优先 + 离线下回退到本地汇总。
class StatsCubit extends Cubit<StatsState> {
  StatsCubit({required StatsRepository repo})
      : _repo = repo,
        super(const StatsState());

  final StatsRepository _repo;

  Future<void> load() async {
    emit(const StatsState(loading: true));
    try {
      final s = await _repo.fetchStats();
      emit(StatsState(loading: false, summary: s));
    } catch (e) {
      emit(StatsState(loading: false, error: '$e'));
    }
  }
}
