import 'package:equatable/equatable.dart';

import '../../../models/essay.dart';

class EssayState extends Equatable {
  const EssayState({
    this.items = const [],
    this.loading = false,
    this.error,
  });

  final List<Essay> items;
  final bool loading;
  final String? error;

  EssayState copyWith({
    List<Essay>? items,
    bool? loading,
    String? error,
  }) {
    return EssayState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [items, loading, error];
}
