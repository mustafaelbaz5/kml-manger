import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/geometry_issue.dart';
import '../../data/models/placemark.dart';
import 'kml_geometry_issue_row.dart';

class KmlGeometryIssuesList extends StatelessWidget {
  const KmlGeometryIssuesList({
    super.key,
    required this.issues,
    required this.placemarks,
    this.selectedIssue,
    this.onIssueSelected,
  });

  final List<GeometryIssue> issues;
  final List<Placemark> placemarks;
  final GeometryIssue? selectedIssue;
  final ValueChanged<GeometryIssue>? onIssueSelected;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    if (issues.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: rh(32)),
        child: Center(
          child: Text(
            'kml_geometry_qc.no_issues'.tr(),
            style: AppTextStyles.font14Regular.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(rr(12)),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          for (final issue in issues)
            KmlGeometryIssueRow(
              issue: issue,
              placemarks: placemarks,
              isSelected: identical(issue, selectedIssue),
              onTap: onIssueSelected == null
                  ? null
                  : () => onIssueSelected!(issue),
            ),
        ],
      ),
    );
  }
}
