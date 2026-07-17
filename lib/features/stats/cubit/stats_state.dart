part of 'stats_cubit.dart';

class StatsState extends Equatable {
  const StatsState({
    this.summary = const StatsSummary(),
    this.loading = false,
    this.error,
  });
  final StatsSummary summary;
  final bool loading;
  final String? error;

  @override
  List<Object?> get props => [summary, loading, error];
}
