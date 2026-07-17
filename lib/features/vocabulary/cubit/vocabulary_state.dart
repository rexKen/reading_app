part of 'vocabulary_cubit.dart';

class VocabularyState extends Equatable {
  const VocabularyState({this.items = const [], this.message});
  final List<VocabularyItem> items;
  final String? message;

  VocabularyState copyWith({
    List<VocabularyItem>? items,
    Object? message = _sentinel,
  }) {
    return VocabularyState(
      items: items ?? this.items,
      message: message == _sentinel ? this.message : message as String?,
    );
  }

  @override
  List<Object?> get props => [items, message];
}

const Object _sentinel = Object();
