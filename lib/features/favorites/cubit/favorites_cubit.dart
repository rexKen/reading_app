import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../models/article.dart';
import '../../../models/favorite.dart';
import '../../../repositories/article_repository.dart';
import '../../../repositories/favorite_repository.dart';
import '../../../repositories/reading_progress_repository.dart';

part 'favorites_state.dart';

/// 收藏列表 Cubit：联合收藏关系 + 文章详情（题图/分类/难度）。
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required FavoriteRepository favoriteRepo,
    required ArticleRepository articleRepo,
    required ReadingProgressRepository progressRepo,
    required this.userId,
  })  : _favRepo = favoriteRepo,
        _artRepo = articleRepo,
        _progRepo = progressRepo,
        super(const FavoritesState()) {
    _favSub = _favRepo.watchAll(userId).listen((items) {
      _favorites = items;
      _refresh();
    });
    _progressSub = _progRepo.watchAll(userId).listen((_) => _refresh());
  }

  final FavoriteRepository _favRepo;
  final ArticleRepository _artRepo;
  final ReadingProgressRepository _progRepo;
  final int userId;

  StreamSubscription<List<Favorite>>? _favSub;
  StreamSubscription? _progressSub;
  List<Favorite> _favorites = const [];
  final Map<int, Article> _articles = {};

  Future<void> toggle(int articleId) async {
    await _favRepo.toggle(userId, articleId);
  }

  Future<void> _refresh() async {
    final result = <FavoriteArticleView>[];
    for (final f in _favorites) {
      var art = _articles[f.articleId];
      art ??= await _artRepo.watchArticleAsArticle(f.articleId).first;
      if (art != null) _articles[art.id] = art;
      if (art != null) {
        result.add(FavoriteArticleView(favorite: f, article: art));
      }
    }
    emit(state.copyWith(items: result));
  }

  @override
  Future<void> close() async {
    await _favSub?.cancel();
    await _progressSub?.cancel();
    return super.close();
  }
}
