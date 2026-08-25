class PythonServiceConfig {
  PythonServiceConfig._();

  /// Local-only service — no external environment switch needed.
  static const int port = 8765;
  static const String baseUrl = 'http://127.0.0.1:$port';
  static const String healthPath = '/health';
  static const Duration healthCheckTimeout = Duration(seconds: 1);
  static const Duration startupTimeout = Duration(seconds: 15);
}
