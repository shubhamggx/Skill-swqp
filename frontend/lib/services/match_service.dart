import '../models/match_model.dart';
import 'api_client.dart';

class MatchService {
  final _dio = ApiClient.instance;

  Future<List<MatchModel>> getMatches() async {
    try {
      final res = await _dio.get('/matches/');
      final list = res.data['matches'] as List<dynamic>;
      return list.map((e) => MatchModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }
}
