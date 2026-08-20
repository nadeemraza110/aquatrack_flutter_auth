import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/network/dio_client.dart';
import '../data/auth_repository.dart';
import '../models/auth_models.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Single source of truth for "are we logged in, and as whom".
/// Screens listen to this via Provider/Consumer instead of managing their
/// own auth flags.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepository _repository;

  AuthStatus status = AuthStatus.unknown;
  AuthUser? user;

  bool isLoading = false;
  String? errorMessage;

  /// Called on app start (from the splash screen) to silently try to
  /// restore a session from the stored refresh token.
  Future<void> restoreSession() async {
    final restoredUser = await _repository.tryRestoreSession();
    if (restoredUser != null) {
      user = restoredUser;
      status = AuthStatus.authenticated;
    } else {
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login({required String username, required String password}) {
    return _runGuarded(() async {
      user = await _repository.login(username: username, password: password);
      status = AuthStatus.authenticated;
    });
  }

  Future<bool> registerCustomer({
    required String username,
    required String email,
    required String password,
  }) {
    return _runGuarded(() async {
      await _repository.registerCustomer(
        username: username,
        email: email,
        password: password,
      );
    });
  }

  Future<bool> registerPlantOwner({
    required String username,
    required String email,
    required String password,
    required String phone,
  }) {
    return _runGuarded(() async {
      await _repository.registerPlantOwner(
        username: username,
        email: email,
        password: password,
        phone: phone,
      );
    });
  }

  Future<void> logout() async {
    await _repository.logout();
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Called by [DioClient] when a refresh attempt fails outright (refresh
  /// token itself expired/invalid) so the UI can drop back to login.
  void forceLogout() {
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> _runGuarded(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
      isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      isLoading = false;
      errorMessage = extractErrorMessage(e);
      notifyListeners();
      return false;
    } catch (e) {
      isLoading = false;
      errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    }
  }
}
