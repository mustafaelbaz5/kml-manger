import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api/dio_factory.dart';
import '../networking/network_info.dart';
import '../utils/app_constants.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import '../config/app_config.dart';
import '../service/python_service_config.dart';
import '../service/python_service_manager.dart';
import '../service/secure_storage.dart';
import '../../features/kml_manager/data/kml_repository.dart';

final getIt = GetIt.instance;

Future<void> setUpDependencies() async {
  // --- External ---
  getIt.registerLazySingleton(() => InternetConnectionChecker.createInstance());
  final FlutterSecureStorage flutterSecureStorage =
      const FlutterSecureStorage();

  if (!getIt.isRegistered<SecureStorage>()) {
    getIt.registerLazySingleton<SecureStorage>(
      () => SecureStorage(flutterSecureStorage),
    );
  }

  // --- Core ---
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));

  // --- Dio ---
  getIt.registerLazySingleton<Dio>(
    () => DioFactory.create(
      baseUrl: AppConfig.baseUrl,
      getToken: () =>
          getIt<SecureStorage>().read(key: AppConstants.userDataKey),
      enableLogging: AppConfig.enableLogging,
    ),
  );

  // --- Python KML Service ---
  getIt.registerLazySingleton<PythonServiceManager>(
    () => PythonServiceManager(),
  );
  getIt.registerLazySingleton<Dio>(
    () => DioFactory.create(
      baseUrl: PythonServiceConfig.baseUrl,
      getToken: () async => null,
      enableLogging: AppConfig.enableLogging,
    ),
    instanceName: kmlServiceDioInstanceName,
  );

  // --- Repositories ---
  // getIt.registerLazySingleton(() => AuthRepository(getIt()));
  getIt.registerLazySingleton<KmlRepository>(
    () => KmlRepositoryImpl(getIt<Dio>(instanceName: kmlServiceDioInstanceName)),
  );

  // --- Use Cases ---
  // getIt.registerFactory(() => LoginUseCase(getIt()));
}

const String kmlServiceDioInstanceName = 'kmlService';
