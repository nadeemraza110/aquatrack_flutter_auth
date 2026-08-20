import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps [FlutterSecureStorage] for everything auth needs to persist:
/// access token, refresh token, and a small snapshot of the logged-in user.
class SecureStorage {
  SecureStorage._internal();
  static final SecureStorage instance = SecureStorage._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kUserId = 'user_id';
  static const _kUsername = 'username';
  static const _kEmail = 'email';
  static const _kRole = 'role';

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required int userId,
    required String username,
    required String email,
    required String role,
  }) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
      _storage.write(key: _kUserId, value: userId.toString()),
      _storage.write(key: _kUsername, value: username),
      _storage.write(key: _kEmail, value: email),
      _storage.write(key: _kRole, value: role),
    ]);
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
    ]);
  }

  Future<String?> get accessToken => _storage.read(key: _kAccessToken);
  Future<String?> get refreshToken => _storage.read(key: _kRefreshToken);
  Future<String?> get username => _storage.read(key: _kUsername);
  Future<String?> get email => _storage.read(key: _kEmail);
  Future<String?> get role => _storage.read(key: _kRole);
  Future<String?> get userId => _storage.read(key: _kUserId);

  Future<bool> get hasSession async {
    final token = await refreshToken;
    return token != null && token.isNotEmpty;
  }

  Future<void> clear() async {
    await _storage.deleteAll();
  }
}
