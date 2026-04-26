import 'package:dio/dio.dart';
import '../models/skill_model.dart';
import 'api_client.dart';

class SkillService {
  final _dio = ApiClient.instance;

  Future<List<SkillModel>> getAllSkills() async {
    try {
      final res = await _dio.get('/skills/');
      return (res.data as List).map((e) => SkillModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<UserSkillModel>> getMySkills() async {
    try {
      final res = await _dio.get('/my-skills/');
      return (res.data as List).map((e) => UserSkillModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> addSkill({
    required int skillId,
    required String skillType,
    String level = 'intermediate',
  }) async {
    try {
      final res = await _dio.post('/add-skill/', data: {
        'skill_id': skillId,
        'skill_type': skillType,
        'level': level,
      });
      return {'success': true, 'data': UserSkillModel.fromJson(res.data)};
    } on DioException catch (e) {
      return {
        'success': false,
        'error': e.response?.data?.toString() ?? 'Failed to add skill'
      };
    }
  }

  Future<bool> removeSkill(int userSkillId) async {
    try {
      await _dio.delete('/remove-skill/$userSkillId/');
      return true;
    } catch (_) {
      return false;
    }
  }
}
