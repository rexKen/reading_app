import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

/// 通用响应包裹，对齐后端 `Response{status, msg, data}`。
@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  const ApiResponse({
    required this.status,
    required this.msg,
    this.data,
  });

  final int status;
  final String msg;
  final T? data;

  bool get isSuccess => status == 200;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$ApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);
}

/// 分页信息，对齐后端 `Pagination`。
@JsonSerializable()
class Pagination {
  const Pagination({
    required this.total,
    required this.page,
    required this.size,
    required this.pages,
  });

  final int total;
  final int page;
  final int size;
  final int pages;

  factory Pagination.fromJson(Map<String, dynamic> json) =>
      _$PaginationFromJson(json);

  Map<String, dynamic> toJson() => _$PaginationToJson(this);
}
