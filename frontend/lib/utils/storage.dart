import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'constants.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await _storage.write(key: kAccessTokenKey, value: access);
    await _storage.write(key: kRefreshTokenKey, value: refresh);
  }

  static Future<String?> getAccess() => _storage.read(key: kAccessTokenKey);
  static Future<String?> getRefresh() => _storage.read(key: kRefreshTokenKey);

  static Future<void> saveUserId(int id) =>
      _storage.write(key: kUserIdKey, value: id.toString());

  static Future<int?> getUserId() async {
    final val = await _storage.read(key: kUserIdKey);
    return val != null ? int.tryParse(val) : null;
  }

  static Future<void> clearAll() => _storage.deleteAll();
  static Future<bool> hasToken() async => (await getAccess()) != null;
}
