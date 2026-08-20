import '../../../core/config/api_config.dart';
import '../../../core/network/dio_client.dart';
import '../models/auth_models.dart';

/// Talks directly to the /api/auth/** endpoints. Kept separate from
/// [AuthRepository] so the HTTP concerns and the session/state concerns
/// don't get mixed together.
class AuthApiService {
  AuthApiService(this._client);

  final DioClient _client;

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _client.dio.post(
      ApiConfig.login,
      data: request.toJson(),
    );
    return LoginResponse.fromJson(response.data);
  }

  Future<UserResponse> registerCustomer(RegisterRequest request) async {
    final response = await _client.dio.post(
      ApiConfig.registerCustomer,
      data: request.toJson(),
    );
    return UserResponse.fromJson(response.data);
  }

  Future<UserResponse> registerPlantOwner(
    PlantOwnerRegisterRequest request,
  ) async {
    final response = await _client.dio.post(
      ApiConfig.registerPlantOwner,
      data: request.toJson(),
    );
    return UserResponse.fromJson(response.data);
  }

  Future<RefreshResponse> refresh(RefreshTokenRequest request) async {
    final response = await _client.dio.post(
      ApiConfig.refresh,
      data: request.toJson(),
    );
    return RefreshResponse.fromJson(response.data);
  }
}
