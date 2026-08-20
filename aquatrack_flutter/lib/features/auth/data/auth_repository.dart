import '../../../core/storage/secure_storage.dart';
import '../models/auth_models.dart';
import 'auth_api_service.dart';

/// A lightweight snapshot of the signed-in user kept in memory + storage.
class AuthUser {
  final int id;
  final String username;
  final String email;
  final UserRole role;

  AuthUser({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
  });
}

class AuthRepository {
  AuthRepository(this._api);

  final AuthApiService _api;
  final SecureStorage _storage = SecureStorage.instance;

  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    final response = await _api.login(
      LoginRequest(username: username, password: password),
    );

    await _storage.saveSession(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      userId: response.id,
      username: response.username,
      email: response.email,
      role: response.role.toJson(),
    );

    return AuthUser(
      id: response.id,
      username: response.username,
      email: response.email,
      role: response.role,
    );
  }

  Future<UserResponse> registerCustomer({
    required String username,
    required String email,
    required String password,
  }) {
    return _api.registerCustomer(
      RegisterRequest(username: username, email: email, password: password),
    );
  }

  Future<UserResponse> registerPlantOwner({
    required String username,
    required String email,
    required String password,
    required String phone,
  }) {
    return _api.registerPlantOwner(
      PlantOwnerRegisterRequest(
        username: username,
        email: email,
        password: password,
        phone: phone,
      ),
    );
  }

  /// Attempts to restore a session on app start using the stored refresh
  /// token. Returns the restored user, or null if there's no valid session.
  Future<AuthUser?> tryRestoreSession() async {
    final hasSession = await _storage.hasSession;
    if (!hasSession) return null;

    try {
      final refreshToken = await _storage.refreshToken;
      final response = await _api.refresh(
        RefreshTokenRequest(refreshToken: refreshToken!),
      );
      await _storage.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );

      final id = await _storage.userId;
      final username = await _storage.username;
      final email = await _storage.email;
      final role = await _storage.role;
      if (id == null || username == null || email == null || role == null) {
        return null;
      }

      return AuthUser(
        id: int.parse(id),
        username: username,
        email: email,
        role: UserRole.fromJson(role),
      );
    } catch (_) {
      await _storage.clear();
      return null;
    }
  }

  Future<void> logout() async {
    await _storage.clear();
  }
}
