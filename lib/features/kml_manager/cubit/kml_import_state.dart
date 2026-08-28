import 'package:equatable/equatable.dart';

import '../../../core/errors/failure.dart';
import '../data/models/kml_analysis.dart';

enum KmlImportStatus { initial, pickingFile, analyzing, success, failure }

class KmlImportState extends Equatable {
  final KmlImportStatus status;
  final KmlAnalysis? analysis;
  final Failure? failure;

  /// Path of the originally-picked file — kept only to re-read its bytes at
  /// export time. Never written to; the app never touches this file.
  final String? sourceFilePath;

  const KmlImportState({
    required this.status,
    this.analysis,
    this.failure,
    this.sourceFilePath,
  });

  factory KmlImportState.initial() =>
      const KmlImportState(status: KmlImportStatus.initial);

  bool get isLoading =>
      status == KmlImportStatus.pickingFile ||
      status == KmlImportStatus.analyzing;

  KmlImportState copyWith({
    final KmlImportStatus? status,
    final KmlAnalysis? analysis,
    final Failure? failure,
    final String? sourceFilePath,
  }) {
    return KmlImportState(
      status: status ?? this.status,
      analysis: analysis ?? this.analysis,
      failure: failure,
      sourceFilePath: sourceFilePath ?? this.sourceFilePath,
    );
  }

  @override
  List<Object?> get props => [status, analysis, failure, sourceFilePath];
}
