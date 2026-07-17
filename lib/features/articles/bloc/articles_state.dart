part of 'articles_bloc.dart';

enum RefreshStatus { initial, loading, loadingMore, success, failure }

class ArticlesState extends Equatable {
  const ArticlesState({
    this.articles = const [],
    this.category,
    this.difficulty,
    this.keyword,
    this.refreshStatus = RefreshStatus.initial,
    this.error,
    this.page = 1,
    this.pageSize = 20,
    this.hasMore = true,
  });

  final List<Article> articles;

  /// 当前筛选
  final String? category;
  final String? difficulty;
  final String? keyword;

  final RefreshStatus refreshStatus;
  final String? error;

  /// 分页
  final int page;
  final int pageSize;
  final bool hasMore;

  bool get isRefreshing => refreshStatus == RefreshStatus.loading;
  bool get isLoadingMore => refreshStatus == RefreshStatus.loadingMore;
  bool get hasError => refreshStatus == RefreshStatus.failure;
  bool get isEmpty => articles.isEmpty && refreshStatus != RefreshStatus.loading;

  ArticlesState copyWith({
    List<Article>? articles,
    Object? category = _sentinel,
    Object? difficulty = _sentinel,
    Object? keyword = _sentinel,
    RefreshStatus? refreshStatus,
    Object? error = _sentinel,
    int? page,
    int? pageSize,
    bool? hasMore,
  }) {
    return ArticlesState(
      articles: articles ?? this.articles,
      category: category == _sentinel ? this.category : category as String?,
      difficulty:
          difficulty == _sentinel ? this.difficulty : difficulty as String?,
      keyword: keyword == _sentinel ? this.keyword : keyword as String?,
      refreshStatus: refreshStatus ?? this.refreshStatus,
      error: error == _sentinel ? this.error : error as String?,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      hasMore: hasMore ?? this.hasMore,
    );
  }

  @override
  List<Object?> get props => [
        articles,
        category,
        difficulty,
        keyword,
        refreshStatus,
        error,
        page,
        pageSize,
        hasMore,
      ];
}

const Object _sentinel = Object();
