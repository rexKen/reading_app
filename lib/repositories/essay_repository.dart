import '../../../core/network/api_service.dart';
import '../../../models/essay.dart';

/// Essay 仓储（脚手架生成）。
class EssayRepository {
  EssayRepository({required ApiService api}) : _api = api;
  final ApiService _api;

  Future<List<Essay>> list({int limit = 20, int offset = 0}) async {
    final resp = await _api.dio.get('/essays',
        queryParameters: {'limit': limit, 'offset': offset});
    final data = resp.data as List;
    return data.map((j) => Essay.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<Essay> get(int id) async {
    final resp = await _api.dio.get('/essays/$id');
    return Essay.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<Essay> create(Essay item) async {
    final resp = await _api.dio.post('/essays', data: item.toJson());
    return Essay.fromJson(resp.data as Map<String, dynamic>);
  }
}
