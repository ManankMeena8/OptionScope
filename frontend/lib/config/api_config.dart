/// Backend API configuration.
///
/// Override at build/run time:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000`
abstract final class ApiConfig {
  /// Android emulator loopback to the host machine.
  static const String defaultBaseUrl = 'http://10.0.2.2:3000';

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultBaseUrl,
  );

  static const Duration timeout = Duration(seconds: 20);
}
