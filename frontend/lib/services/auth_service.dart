import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../utils/storage.dart';
import 'api_client.dart';

class AuthService {
  final _dio = ApiClient.instance;

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post('/register/', data: {
        'username': username,
        'email': email,
        'password': password,
      });
      await _saveSession(res.data);
      return {'success': true, 'user': UserModel.fromJson(res.data['user'])};
    } on DioException catch (e) {
      return {'success': false, 'error': _extractError(e)};
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post('/login/', data: {
        'email': email,
        'password': password,
      });
      await _saveSession(res.data);
      return {'success': true, 'user': UserModel.fromJson(res.data['user'])};
    } on DioException catch (e) {
      return {'success': false, 'error': _extractError(e)};
    }
  }

  Future<void> logout() async {
    try {
      final refresh = await SecureStorage.getRefresh();
      await _dio.post('/logout/', data: {'refresh': refresh});
    } catch (_) {}
    await SecureStorage.clearAll();
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    await SecureStorage.saveTokens(
      access: data['access'],
      refresh: data['refresh'],
    );
    final userId = data['user']?['id'];
    if (userId != null) await SecureStorage.saveUserId(userId);
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      if (data.containsKey('error')) return data['error'];
      final first = data.values.first;
      if (first is List) return first.first.toString();
      return first.toString();
    }
    return 'Something went wrong. Please try again.';
  }
}
