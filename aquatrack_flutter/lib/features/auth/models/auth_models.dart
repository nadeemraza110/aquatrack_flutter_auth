/// Mirrors backend `UserRole` enum: ADMIN, PLANT_OWNER, CUSTOMER
enum UserRole {
  admin,
  plantOwner,
  customer;

  static UserRole fromJson(String value) {
    switch (value) {
      case 'ADMIN':
        return UserRole.admin;
      case 'PLANT_OWNER':
        return UserRole.plantOwner;
      case 'CUSTOMER':
      default:
        return UserRole.customer;
    }
  }

  String toJson() {
    switch (this) {
      case UserRole.admin:
        return 'ADMIN';
      case UserRole.plantOwner:
        return 'PLANT_OWNER';
      case UserRole.customer:
        return 'CUSTOMER';
    }
  }

  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.plantOwner:
        return 'Plant Owner';
      case UserRole.customer:
        return 'Customer';
    }
  }
}

/// POST /api/auth/login
class LoginRequest {
  final String username;
  final String password;

  LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
      };
}

/// POST /api/auth/register/customer
class RegisterRequest {
  final String username;
  final String email;
  final String password;

  RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'password': password,
      };
}

/// POST /api/auth/register/plant-owner
class PlantOwnerRegisterRequest {
  final String username;
  final String email;
  final String password;
  final String phone;

  PlantOwnerRegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'password': password,
        'phone': phone,
      };
}

/// POST /api/auth/refresh
class RefreshTokenRequest {
  final String refreshToken;

  RefreshTokenRequest({required this.refreshToken});

  Map<String, dynamic> toJson() => {'refreshToken': refreshToken};
}

/// Response of /api/auth/login
class LoginResponse {
  final int id;
  final String username;
  final String email;
  final UserRole role;
  final String accessToken;
  final String refreshToken;

  LoginResponse({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.accessToken,
    required this.refreshToken,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        id: json['id'] as int,
        username: json['username'] as String,
        email: json['email'] as String,
        role: UserRole.fromJson(json['role'] as String),
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );
}

/// Response of /api/auth/register/*
class UserResponse {
  final int id;
  final String username;
  final String email;
  final String? createdAt;

  UserResponse({
    required this.id,
    required this.username,
    required this.email,
    this.createdAt,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) => UserResponse(
        id: json['id'] as int,
        username: json['username'] as String,
        email: json['email'] as String,
        createdAt: json['createdAt'] as String?,
      );
}

/// Response of /api/auth/refresh
class RefreshResponse {
  final String accessToken;
  final String refreshToken;

  RefreshResponse({required this.accessToken, required this.refreshToken});

  factory RefreshResponse.fromJson(Map<String, dynamic> json) =>
      RefreshResponse(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );
}

/// Backend error shape: { status, error, timestamp }
class ApiErrorResponse {
  final int status;
  final String error;

  ApiErrorResponse({required this.status, required this.error});

  factory ApiErrorResponse.fromJson(Map<String, dynamic> json) =>
      ApiErrorResponse(
        status: json['status'] as int? ?? 0,
        error: json['error'] as String? ?? 'Something went wrong',
      );
}
