import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/geometry_issue.dart';
import '../../data/models/placemark.dart';

class KmlGeometryIssueRow extends StatelessWidget {
  const KmlGeometryIssueRow({
    super.key,
    required this.issue,
    required this.placemarks,
    this.isSelected = false,
    this.onTap,
  });

  final GeometryIssue issue;
  final List<Placemark> placemarks;
  final bool isSelected;
  final VoidCallback? onTap;

  String _titleFor(final int index) {
    final match = placemarks.where((final p) => p.index == index);
    return match.isEmpty ? '#$index' : match.first.displayTitle;
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final severityColor = issue.isSmall ? AppColors.amber200 : AppColors.red200;
    final subjects = issue.placemarkIndices.map(_titleFor).join(' ↔ ');

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: rw(12), vertical: rh(10)),
        decoration: BoxDecoration(
          color: isSelected
              ? context.theme.colorScheme.primary.withValues(alpha: 0.08)
              : null,
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subjects,
                    style: AppTextStyles.font14SemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  verticalSpacing(2),
                  Text(
                    _detailText(),
                    style: AppTextStyles.font12Regular.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpacing(8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: rw(8), vertical: rh(4)),
              decoration: BoxDecoration(
                color: severityColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(rr(6)),
              ),
              child: Text(
                issue.isSmall
                    ? 'kml_geometry_qc.severity_small'.tr()
                    : 'kml_geometry_qc.severity_large'.tr(),
                style: AppTextStyles.font12Regular.copyWith(color: severityColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _detailText() {
    final kindLabel = 'kml_geometry_qc.kind.${issue.kind}'.tr();
    if (issue.distanceMeters != null) {
      return '$kindLabel · ${issue.distanceMeters!.toStringAsFixed(3)} m';
    }
    if (issue.areaSquareMeters != null) {
      return '$kindLabel · ${issue.areaSquareMeters!.toStringAsFixed(1)} m²';
    }
    return kindLabel;
  }
}
