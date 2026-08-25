import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'kml_settings_state.dart';

class KmlSettingsCubit extends HydratedCubit<KmlSettingsState> {
  KmlSettingsCubit() : super(KmlSettingsState.initial());

  static const _gapKey = 'gapThresholdMeters';
  static const _overlapKey = 'overlapThresholdSquareMeters';

  void updateGapThreshold(final double meters) {
    emit(state.copyWith(gapThresholdMeters: meters));
  }

  void updateOverlapThreshold(final double squareMeters) {
    emit(state.copyWith(overlapThresholdSquareMeters: squareMeters));
  }

  @override
  KmlSettingsState? fromJson(final Map<String, dynamic> json) {
    try {
      return KmlSettingsState(
        gapThresholdMeters: (json[_gapKey] as num).toDouble(),
        overlapThresholdSquareMeters: (json[_overlapKey] as num).toDouble(),
      );
    } catch (_) {
      return KmlSettingsState.initial();
    }
  }

  @override
  Map<String, dynamic>? toJson(final KmlSettingsState state) {
    return {
      _gapKey: state.gapThresholdMeters,
      _overlapKey: state.overlapThresholdSquareMeters,
    };
  }
}
