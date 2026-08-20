import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../storage/secure_storage.dart';
import '../../features/auth/models/auth_models.dart';

/// Called when the refresh token itself is invalid/expired and the user
/// must be logged out and sent back to the login screen.
typedef OnSessionExpired = void Function();

/// Thin wrapper around [Dio] that:
///  - attaches the access token to every request except /auth/**
///  - on a 401, tries /api/auth/refresh once and retries the original call
///  - queues concurrent requests while a refresh is in-flight so we don't
///    fire multiple refresh calls at once
class DioClient {
  DioClient._internal(this._onSessionExpired) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!options.path.contains('/auth/')) {
            final token = await SecureStorage.instance.accessToken;
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          final isAuthRoute = error.requestOptions.path.contains('/auth/');
          final is401 = error.response?.statusCode == 401;

          if (is401 && !isAuthRoute) {
            try {
              final newAccessToken = await _refreshAccessToken();
              if (newAccessToken != null) {
                final retryOptions = error.requestOptions;
                retryOptions.headers['Authorization'] =
                    'Bearer $newAccessToken';
                final response = await _dio.fetch(retryOptions);
                return handler.resolve(response);
              }
            } catch (_) {
              // fall through to session expiry below
            }
            await SecureStorage.instance.clear();
            _onSessionExpired();
          }
          handler.next(error);
        },
      ),
    );
  }

  static DioClient? _instance;
  static DioClient init(OnSessionExpired onSessionExpired) {
    _instance ??= DioClient._internal(onSessionExpired);
    return _instance!;
  }

  static DioClient get instance {
    assert(_instance != null, 'DioClient.init() must be called first');
    return _instance!;
  }

  late final Dio _dio;
  final OnSessionExpired _onSessionExpired;

  Dio? _refreshDio;
  Future<String?>? _refreshInFlight;

  Dio get dio => _dio;

  /// A separate plain Dio instance (no interceptors) used only for calling
  /// /auth/refresh, so we never accidentally recurse into the interceptor.
  Dio get _plainDio => _refreshDio ??= Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: ApiConfig.connectTimeout,
          receiveTimeout: ApiConfig.receiveTimeout,
          headers: {'Content-Type': 'application/json'},
        ),
      );

  /// Ensures only one refresh call is in flight at a time; concurrent
  /// callers await the same future.
  Future<String?> _refreshAccessToken() {
    return _refreshInFlight ??= _doRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<String?> _doRefresh() async {
    final refreshToken = await SecureStorage.instance.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final response = await _plainDio.post(
      ApiConfig.refresh,
      data: RefreshTokenRequest(refreshToken: refreshToken).toJson(),
    );

    final refreshed = RefreshResponse.fromJson(response.data);
    await SecureStorage.instance.saveTokens(
      accessToken: refreshed.accessToken,
      refreshToken: refreshed.refreshToken,
    );
    return refreshed.accessToken;
  }
}

/// Extracts a human-readable message from a [DioException], falling back
/// to something reasonable if the backend didn't send the expected shape.
String extractErrorMessage(DioException e) {
  final data = e.response?.data;
  if (data is Map<String, dynamic> && data['error'] != null) {
    try {
      return ApiErrorResponse.fromJson(data).error;
    } catch (_) {
      return data['error'].toString();
    }
  }
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError) {
    return 'Could not reach the server. Check your connection and try again.';
  }
  return 'Something went wrong. Please try again.';
}
