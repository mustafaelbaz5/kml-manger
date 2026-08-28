import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

/// A geometry-QC issue's proposed fix that the user has explicitly approved
/// for a given placemark. Only approved fixes are ever applied at export —
/// per CLAUDE.md §7, nothing above threshold is auto-applied.
class ApprovedGeometryFix extends Equatable {
  final int placemarkIndex;
  final List<LatLng> newOuterRing;

  const ApprovedGeometryFix({
    required this.placemarkIndex,
    required this.newOuterRing,
  });

  @override
  List<Object?> get props => [placemarkIndex, newOuterRing];
}
