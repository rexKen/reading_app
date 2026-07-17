import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../core/sync/sync_engine.dart';
import '../../../models/article.dart';
import '../../../repositories/article_repository.dart';

part 'articles_event.dart';
part 'articles_state.dart';

/// 文章列表 BLoC。
///
/// 状态由两个事实构成：
/// - `articlesStream`：仓储返回的 Drift 本地表，UI 直接订阅。
/// - `refreshStatus`：最近一次远端刷新的状态（初始/加载中/成功/失败）。
class ArticlesBloc extends Bloc<ArticlesEvent, ArticlesState> {
  ArticlesBloc({
    required ArticleRepository repository,
    SyncEngine? syncEngine,
  })  : _repo = repository,
        _syncEngine = syncEngine,
        super(const ArticlesState()) {
    on<ArticlesSubscribed>(_onSubscribed);
    on<ArticlesRefreshed>(_onRefreshed);
    on<ArticlesLoadMore>(_onLoadMore);
    on<ArticlesFilterChanged>(_onFilterChanged);
    // 内部事件：本地 Drift watch 推数据过来时用。
    on<_ArticlesLocalUpdated>(_onLocalUpdated);

    // ignore: avoid_print
    print('[ArticlesBloc] ctor, dispatch ArticlesSubscribed');
    // 默认订阅本地数据流
    add(const ArticlesSubscribed());
  }

  final ArticleRepository _repo;
  final SyncEngine? _syncEngine;
  StreamSubscription<List<Article>>? _streamSub;

  Future<void> _onSubscribed(
    ArticlesSubscribed event,
    Emitter<ArticlesState> emit,
  ) async {
    await _streamSub?.cancel();
    // watch stream 的回调是异步的；不能在 stream listener 内直接 emit
    // （会触发 bloc 8 的 _isCompleted 断言）。改成派发内部事件。
    _streamSub = _repo
        .watchArticlesAsArticles(
          category: state.category,
          difficulty: state.difficulty,
          keyword: state.keyword,
        )
        .listen((items) {
      add(_ArticlesLocalUpdated(items));
    });
    // 首次进入：先做一次 push 把本地老数据同步上去，再拉
    unawaited(_syncEngine?.syncNow());
    add(const ArticlesRefreshed());
  }

  void _onLocalUpdated(_ArticlesLocalUpdated event, Emitter<ArticlesState> emit) {
    emit(state.copyWith(articles: event.items));
  }

  Future<void> _onRefreshed(
    ArticlesRefreshed event,
    Emitter<ArticlesState> emit,
  ) async {
    // ignore: avoid_print
    print('[ArticlesBloc] _onRefreshed start');
    emit(state.copyWith(refreshStatus: RefreshStatus.loading, page: 1, hasMore: true));
    try {
      final res = await _repo.fetchAndCacheArticles(
        category: state.category,
        difficulty: state.difficulty,
        search: state.keyword,
        page: 1,
        pageSize: state.pageSize,
      );
      // ignore: avoid_print
      print('[ArticlesBloc] fetch ok, count=${res.count} total=${res.total} hasMore=${res.hasMore}');
      // 顺便触发 push（如果用户在离线时改了收藏/进度，会一起带上）
      unawaited(_syncEngine?.syncNow());
      emit(state.copyWith(
        refreshStatus: RefreshStatus.success,
        page: 1,
        hasMore: res.hasMore,
      ));
    } catch (e, st) {
      // ignore: avoid_print
      print('[ArticlesBloc] fetch ERROR: $e');
      // ignore: avoid_print
      print(st);
      emit(state.copyWith(refreshStatus: RefreshStatus.failure, error: '$e'));
    }
  }

  /// 加载下一页：滚动到底部触发
  Future<void> _onLoadMore(
    ArticlesLoadMore event,
    Emitter<ArticlesState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) return;
    final nextPage = state.page + 1;
    // ignore: avoid_print
    print('[ArticlesBloc] _onLoadMore nextPage=$nextPage');
    emit(state.copyWith(refreshStatus: RefreshStatus.loadingMore, page: nextPage));
    try {
      final res = await _repo.fetchAndCacheArticles(
        category: state.category,
        difficulty: state.difficulty,
        search: state.keyword,
        page: nextPage,
        pageSize: state.pageSize,
      );
      // ignore: avoid_print
      print('[ArticlesBloc] loadMore ok, count=${res.count} hasMore=${res.hasMore}');
      emit(state.copyWith(
        refreshStatus: RefreshStatus.success,
        hasMore: res.hasMore,
      ));
    } catch (e, st) {
      // ignore: avoid_print
      print('[ArticlesBloc] loadMore ERROR: $e');
      // ignore: avoid_print
      print(st);
      emit(state.copyWith(
        refreshStatus: RefreshStatus.failure,
        error: '$e',
        // page 恢复（不要因为失败而把 page 推得太前）
        page: state.page - 1,
      ));
    }
  }

  Future<void> _onFilterChanged(
    ArticlesFilterChanged event,
    Emitter<ArticlesState> emit,
  ) async {
    emit(state.copyWith(
      category: event.category,
      difficulty: event.difficulty,
      keyword: event.keyword,
      refreshStatus: RefreshStatus.initial,
    ));
    await _streamSub?.cancel();
    _streamSub = _repo
        .watchArticlesAsArticles(
          category: event.category,
          difficulty: event.difficulty,
          keyword: event.keyword,
        )
        .listen((items) {
      add(_ArticlesLocalUpdated(items));
    });
  }

  @override
  Future<void> close() async {
    await _streamSub?.cancel();
    return super.close();
  }
}
