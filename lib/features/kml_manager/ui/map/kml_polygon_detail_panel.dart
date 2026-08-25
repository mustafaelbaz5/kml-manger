import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/placemark.dart';
import '../shared/kml_problem_category_meta.dart';
import 'kml_polygon_detail_section.dart';

/// Full detail panel for a selected polygon: title, description (parsed +
/// raw), coordinates summary, point count, area, bounding box, folder path.
class KmlPolygonDetailPanel extends StatelessWidget {
  const KmlPolygonDetailPanel({
    super.key,
    required this.placemark,
    required this.onClose,
  });

  final Placemark placemark;
  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final metrics = placemark.geometryMetrics;
    final description = placemark.description;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(left: BorderSide(color: colors.border)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    placemark.displayTitle,
                    style: AppTextStyles.font18SemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClose,
                  color: colors.iconSecondary,
                ),
              ],
            ),
            if (placemark.problems.isNotEmpty) ...[
              verticalSpacing(4),
              Wrap(
                spacing: rw(6),
                runSpacing: rh(6),
                children: [
                  for (final problem in placemark.problems)
                    Text(
                      KmlProblemCategoryMeta.labelFor(problem),
                      style: AppTextStyles.font12Regular.copyWith(
                        color: KmlProblemCategoryMeta.colorFor(problem),
                      ),
                    ),
                ],
              ),
            ],
            verticalSpacing(16),
            KmlPolygonDetailSection(
              title: 'kml_detail.section_location'.tr(),
              rows: {
                'kml_detail.folder_path'.tr(): placemark.folderPath.isEmpty
                    ? '—'
                    : placemark.folderPath.join(' / '),
                if (metrics != null) ...{
                  'kml_detail.point_count'.tr(): '${metrics.pointCount}',
                  'kml_detail.area'.tr():
                      '${metrics.areaSquareMeters.toStringAsFixed(1)} ${'kml_detail.square_meters'.tr()} '
                      '(${metrics.areaFeddan.toStringAsFixed(3)} ${'kml_detail.feddan'.tr()})',
                  'kml_detail.bounding_box'.tr():
                      '(${metrics.boundingBox.minLat.toStringAsFixed(5)}, '
                      '${metrics.boundingBox.minLon.toStringAsFixed(5)}) — '
                      '(${metrics.boundingBox.maxLat.toStringAsFixed(5)}, '
                      '${metrics.boundingBox.maxLon.toStringAsFixed(5)})',
                  'kml_detail.geometry_valid'.tr(): metrics.isValid
                      ? 'kml_detail.yes'.tr()
                      : 'kml_detail.no'.tr(),
                },
              },
            ),
            verticalSpacing(16),
            KmlPolygonDetailSection(
              title: 'kml_detail.section_description'.tr(),
              rows: {
                if (description.holdingNumber != null)
                  'kml_detail.holding_number'.tr(): description.holdingNumber!,
                if (description.ownerName != null)
                  'kml_detail.owner_name'.tr(): description.ownerName!,
                if (description.nationalId != null)
                  'kml_detail.national_id'.tr(): description.nationalId!,
                if (description.associationName != null)
                  'kml_detail.association_name'.tr():
                      description.associationName!,
                if (description.basinName != null)
                  'kml_detail.basin_name'.tr(): description.basinName!,
                if (description.landNumber != null)
                  'kml_detail.land_number'.tr(): description.landNumber!,
                if (description.area != null)
                  'kml_detail.description_area'.tr(): description.area!,
                if (description.cropType != null)
                  'kml_detail.crop_type'.tr(): description.cropType!,
                if (description.notes != null)
                  'kml_detail.notes'.tr(): description.notes!,
              },
              emptyText: description.hasDescription
                  ? null
                  : 'kml_detail.no_description'.tr(),
            ),
            if (description.rawText.isNotEmpty) ...[
              verticalSpacing(16),
              Text(
                'kml_detail.section_raw_description'.tr(),
                style: AppTextStyles.font14SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              verticalSpacing(8),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(rw(12)),
                decoration: BoxDecoration(
                  color: colors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(rr(8)),
                ),
                child: Text(
                  description.rawText,
                  style: AppTextStyles.font12Regular.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
