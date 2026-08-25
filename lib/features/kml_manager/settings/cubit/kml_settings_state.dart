import 'package:equatable/equatable.dart';

class KmlSettingsState extends Equatable {
  final double gapThresholdMeters;
  final double overlapThresholdSquareMeters;

  const KmlSettingsState({
    required this.gapThresholdMeters,
    required this.overlapThresholdSquareMeters,
  });

  factory KmlSettingsState.initial() => const KmlSettingsState(
        gapThresholdMeters: 0.05,
        overlapThresholdSquareMeters: 1.0,
      );

  KmlSettingsState copyWith({
    final double? gapThresholdMeters,
    final double? overlapThresholdSquareMeters,
  }) {
    return KmlSettingsState(
      gapThresholdMeters: gapThresholdMeters ?? this.gapThresholdMeters,
      overlapThresholdSquareMeters:
          overlapThresholdSquareMeters ?? this.overlapThresholdSquareMeters,
    );
  }

  @override
  List<Object?> get props => [gapThresholdMeters, overlapThresholdSquareMeters];
}
