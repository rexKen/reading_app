part of 'favorites_cubit.dart';

class FavoriteArticleView extends Equatable {
  const FavoriteArticleView({required this.favorite, required this.article});

  final Favorite favorite;
  final Article article;

  @override
  List<Object?> get props => [favorite, article];
}

class FavoritesState extends Equatable {
  const FavoritesState({this.items = const []});
  final List<FavoriteArticleView> items;

  FavoritesState copyWith({List<FavoriteArticleView>? items}) =>
      FavoritesState(items: items ?? this.items);

  @override
  List<Object?> get props => [items];
}
