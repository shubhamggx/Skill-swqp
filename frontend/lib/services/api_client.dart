import 'package:dio/dio.dart';
import '../utils/constants.dart';
import '../utils/storage.dart';

class ApiClient {
  static Dio? _instance;

  static Dio get instance {
    _instance ??= _createDio();
    return _instance!;
  }

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: kBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: 'application/json',
    ));

    // Auth interceptor — attach access token, refresh on 401
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await SecureStorage.getAccess();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          final refreshed = await _refreshToken(dio);
          if (refreshed) {
            final token = await SecureStorage.getAccess();
            e.requestOptions.headers['Authorization'] = 'Bearer $token';
            final retry = await dio.fetch(e.requestOptions);
            return handler.resolve(retry);
          }
        }
        return handler.next(e);
      },
    ));

    return dio;
  }

  static Future<bool> _refreshToken(Dio dio) async {
    try {
      final refresh = await SecureStorage.getRefresh();
      if (refresh == null) return false;
      final response = await dio.post('/token/refresh/', data: {'refresh': refresh});
      final newAccess = response.data['access'];
      final newRefresh = response.data['refresh'] ?? refresh;
      await SecureStorage.saveTokens(access: newAccess, refresh: newRefresh);
      return true;
    } catch (_) {
      await SecureStorage.clearAll();
      return false;
    }
  }
}
