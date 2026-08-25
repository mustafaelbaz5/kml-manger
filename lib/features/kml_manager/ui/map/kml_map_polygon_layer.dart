import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/themes/app_colors.dart';
import '../../data/models/placemark.dart';

/// Renders every placemark with geometry as a map polygon, color-coded
/// ok (green) vs problem (red), with a highlighted border for the selection
/// (a single selected placemark, or all placemarks involved in a selected
/// geometry QC issue).
class KmlMapPolygonLayer extends StatelessWidget {
  const KmlMapPolygonLayer({
    super.key,
    required this.placemarks,
    required this.hitNotifier,
    required this.selectedIndex,
    this.highlightedIndices = const [],
  });

  final List<Placemark> placemarks;
  final LayerHitNotifier<int> hitNotifier;
  final int? selectedIndex;
  final List<int> highlightedIndices;

  @override
  Widget build(final BuildContext context) {
    return PolygonLayer<int>(
      hitNotifier: hitNotifier,
      polygons: [
        for (final placemark in placemarks)
          Polygon<int>(
            points: placemark.coordinates!.first,
            holePointsList: placemark.coordinates!.length > 1
                ? placemark.coordinates!.sublist(1)
                : null,
            color: (placemark.isOk ? AppColors.green200 : AppColors.red200)
                .withValues(alpha: 0.25),
            borderColor: _borderColorFor(placemark),
            borderStrokeWidth: _isHighlighted(placemark) ? 3 : 1.5,
            hitValue: placemark.index,
          ),
      ],
    );
  }

  bool _isHighlighted(final Placemark placemark) =>
      placemark.index == selectedIndex ||
      highlightedIndices.contains(placemark.index);

  Color _borderColorFor(final Placemark placemark) {
    if (_isHighlighted(placemark)) return AppColors.primary200;
    return placemark.isOk ? AppColors.green300 : AppColors.red300;
  }
}
