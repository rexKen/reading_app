import 'package:json_annotation/json_annotation.dart';

import '../../../models/article.dart';
import 'api_response.dart';

part 'article_dto.g.dart';

/// 文章列表数据，对齐后端 `ListResponse`。
@JsonSerializable(explicitToJson: true)
class ArticleListData {
  const ArticleListData({required this.items, this.pagination});

  final List<Article> items;
  final Pagination? pagination;

  factory ArticleListData.fromJson(Map<String, dynamic> json) =>
      _$ArticleListDataFromJson(json);
  Map<String, dynamic> toJson() => _$ArticleListDataToJson(this);
}
