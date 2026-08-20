/// Central place for backend configuration.
///
/// IMPORTANT:
/// - Android emulator -> host machine localhost is 10.0.2.2
/// - iOS simulator    -> host machine localhost is 127.0.0.1 / localhost
/// - Physical device   -> use your machine's LAN IP (e.g. 192.168.100.5)
///
/// Update [baseUrl] to match your Spring Boot server before running.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://10.50.61.64:8080/api';

  // Auth endpoints (relative to baseUrl)
  static const String registerCustomer = '/auth/register/customer';
  static const String registerPlantOwner = '/auth/register/plant-owner';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
