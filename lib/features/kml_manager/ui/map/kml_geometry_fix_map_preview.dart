import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';

/// Small tile-less polygon preview used side-by-side in the geometry fix
/// dialog — the comparison is about vertex positions, not satellite imagery.
class KmlGeometryFixMapPreview extends StatelessWidget {
  const KmlGeometryFixMapPreview({
    super.key,
    required this.label,
    required this.ringsByIndex,
  });

  final String label;
  final Map<int, List<LatLng>> ringsByIndex;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final allPoints = ringsByIndex.values.expand((final ring) => ring).toList();
    final bounds = allPoints.isEmpty ? null : LatLngBounds.fromPoints(allPoints);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.font12Regular.copyWith(color: colors.textSecondary),
        ),
        verticalSpacing(6),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(rr(8)),
            ),
            clipBehavior: Clip.antiAlias,
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: bounds == null
                    ? null
                    : CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(24)),
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                PolygonLayer(
                  polygons: [
                    for (final entry in ringsByIndex.entries)
                      Polygon(
                        points: entry.value,
                        color: AppColors.primary200.withValues(alpha: 0.2),
                        borderColor: AppColors.primary300,
                        borderStrokeWidth: 2,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
