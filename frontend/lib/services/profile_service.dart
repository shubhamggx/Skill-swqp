import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_client.dart';

class ProfileService {
  final _dio = ApiClient.instance;

  Future<UserModel?> getMyProfile() async {
    try {
      final res = await _dio.get('/profile/');
      return UserModel.fromJson(res.data);
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> getUserById(int id) async {
    try {
      final res = await _dio.get('/users/$id/');
      return UserModel.fromJson(res.data);
    } catch (_) {
      return null;
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      final res = await _dio.get('/users/');
      return (res.data as List).map((e) => UserModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    String? username,
    String? firstName,
    String? lastName,
    String? bio,
    String? avatarUrl,
    String? location,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (username != null) data['username'] = username;
      if (firstName != null) data['first_name'] = firstName;
      if (lastName != null) data['last_name'] = lastName;
      if (bio != null) data['bio'] = bio;
      if (avatarUrl != null) data['avatar_url'] = avatarUrl;
      if (location != null) data['location'] = location;

      final res = await _dio.put('/profile/', data: data);
      return {'success': true, 'user': UserModel.fromJson(res.data)};
    } on DioException catch (e) {
      return {'success': false, 'error': e.response?.data?.toString() ?? 'Update failed'};
    }
  }

  Future<Map<String, dynamic>> sendConnect(int userId) async {
    try {
      final res = await _dio.post('/connect/$userId/');
      return {'success': true, 'message': res.data['message']};
    } on DioException catch (e) {
      return {'success': false, 'error': e.response?.data?.toString() ?? 'Failed'};
    }
  }
}
