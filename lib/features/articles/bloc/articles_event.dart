part of 'articles_bloc.dart';

sealed class ArticlesEvent extends Equatable {
  const ArticlesEvent();
  @override
  List<Object?> get props => [];
}

/// 订阅本地文章表。
class ArticlesSubscribed extends ArticlesEvent {
  const ArticlesSubscribed();
}

/// 下拉刷新：触发远端拉取并写入本地。
class ArticlesRefreshed extends ArticlesEvent {
  const ArticlesRefreshed();
}

/// 加载更多（滚动到底部触发）。
class ArticlesLoadMore extends ArticlesEvent {
  const ArticlesLoadMore();
}

/// 筛选变化：重新订阅本地表（远端下次刷新时也会带筛选）。
class ArticlesFilterChanged extends ArticlesEvent {
  const ArticlesFilterChanged({this.category, this.difficulty, this.keyword});
  final String? category;
  final String? difficulty;
  final String? keyword;

  @override
  List<Object?> get props => [category, difficulty, keyword];
}

/// 内部事件：Drift watch stream 推过来的最新列表。
class _ArticlesLocalUpdated extends ArticlesEvent {
  const _ArticlesLocalUpdated(this.items);
  final List<Article> items;
  @override
  List<Object?> get props => [items];
}
