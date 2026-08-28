import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/error_handler.dart';
import '../../../core/errors/failure.dart';
import '../../../core/service/python_service_manager.dart';
import '../data/kml_repository.dart';
import '../settings/cubit/kml_settings_cubit.dart';
import 'kml_import_state.dart';

class KmlImportCubit extends Cubit<KmlImportState> {
  KmlImportCubit({
    required final KmlRepository repository,
    required final PythonServiceManager serviceManager,
    required final KmlSettingsCubit settingsCubit,
  })  : _repository = repository,
        _serviceManager = serviceManager,
        _settingsCubit = settingsCubit,
        super(KmlImportState.initial());

  final KmlRepository _repository;
  final PythonServiceManager _serviceManager;
  final KmlSettingsCubit _settingsCubit;

  Future<void> pickAndAnalyzeFile() async {
    emit(state.copyWith(status: KmlImportStatus.pickingFile));

    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['kml'],
    );

    final path = result?.files.single.path;
    if (path == null) {
      emit(state.copyWith(status: KmlImportStatus.initial));
      return;
    }

    await _analyze(File(path));
  }

  Future<void> _analyze(final File file) async {
    emit(state.copyWith(status: KmlImportStatus.analyzing));
    try {
      await _serviceManager.ensureRunning();
      final settings = _settingsCubit.state;
      final analysis = await _repository.analyzeKmlFile(
        file,
        gapThresholdMeters: settings.gapThresholdMeters,
        overlapThresholdSquareMeters: settings.overlapThresholdSquareMeters,
      );
      emit(
        state.copyWith(
          status: KmlImportStatus.success,
          analysis: analysis,
          sourceFilePath: file.path,
        ),
      );
    } catch (error) {
      final failure = error is Failure
          ? error
          : ErrorHandler.handleFailure(error);
      emit(state.copyWith(status: KmlImportStatus.failure, failure: failure));
    }
  }

  void reset() => emit(KmlImportState.initial());
}
