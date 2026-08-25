import 'package:equatable/equatable.dart';

import '../../../core/errors/failure.dart';
import '../data/models/kml_analysis.dart';

enum KmlImportStatus { initial, pickingFile, analyzing, success, failure }

class KmlImportState extends Equatable {
  final KmlImportStatus status;
  final KmlAnalysis? analysis;
  final Failure? failure;

  const KmlImportState({
    required this.status,
    this.analysis,
    this.failure,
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
  }) {
    return KmlImportState(
      status: status ?? this.status,
      analysis: analysis ?? this.analysis,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, analysis, failure];
}
