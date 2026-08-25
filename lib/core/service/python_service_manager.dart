import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'python_service_config.dart';

/// Owns the lifecycle of the local Python analysis service: starts it as a
/// subprocess on app launch, health-checks it before use, and kills it on
/// app close. Never assume the service is already running — always call
/// [ensureRunning] before making a request against it.
class PythonServiceManager {
  PythonServiceManager({final Dio? healthCheckClient})
      : _healthCheckClient = healthCheckClient ?? Dio();

  final Dio _healthCheckClient;
  Process? _process;

  bool get isRunning => _process != null;

  /// Starts the Python service if it isn't already running, then waits
  /// until it responds to a health check (or throws on timeout).
  Future<void> ensureRunning() async {
    if (await _isHealthy()) return;

    _process ??= await _launchProcess();

    await _waitUntilHealthy();
  }

  Future<Process> _launchProcess() async {
    final executablePath = _resolveExecutablePath();

    final process = await Process.start(
      executablePath.$1,
      executablePath.$2,
      environment: {'PORT': '${PythonServiceConfig.port}'},
      mode: ProcessStartMode.detachedWithStdio,
    );

    if (kDebugMode) {
      process.stdout.transform(const SystemEncoding().decoder).listen(
            (final line) => debugPrint('[python_service] $line'),
          );
      process.stderr.transform(const SystemEncoding().decoder).listen(
            (final line) => debugPrint('[python_service:err] $line'),
          );
    }

    return process;
  }

  /// (executable, arguments) — dev mode runs the venv's python against
  /// run.py; a packaged build runs the PyInstaller-produced exe directly.
  (String, List<String>) _resolveExecutablePath() {
    if (kDebugMode) {
      final serviceDir = _devServiceDir();
      final pythonExe = Platform.isWindows
          ? '$serviceDir\\.venv\\Scripts\\python.exe'
          : '$serviceDir/.venv/bin/python';
      return (pythonExe, ['$serviceDir/run.py']);
    }

    final bundledExe = '${File(Platform.resolvedExecutable).parent.path}'
        '${Platform.pathSeparator}python_service'
        '${Platform.pathSeparator}kml_service.exe';
    return (bundledExe, const []);
  }

  String _devServiceDir() {
    final projectRoot = Directory.current.path;
    return '$projectRoot${Platform.pathSeparator}python_service';
  }

  Future<void> _waitUntilHealthy() async {
    final deadline = DateTime.now().add(PythonServiceConfig.startupTimeout);
    while (DateTime.now().isBefore(deadline)) {
      if (await _isHealthy()) return;
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    throw StateError('Python service did not become healthy in time.');
  }

  Future<bool> _isHealthy() async {
    try {
      final response = await _healthCheckClient.get<dynamic>(
        '${PythonServiceConfig.baseUrl}${PythonServiceConfig.healthPath}',
        options: Options(
          sendTimeout: PythonServiceConfig.healthCheckTimeout,
          receiveTimeout: PythonServiceConfig.healthCheckTimeout,
        ),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  void stop() {
    _process?.kill();
    _process = null;
  }
}
