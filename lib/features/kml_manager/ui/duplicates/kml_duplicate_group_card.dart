import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/duplicate_id_group.dart';
import 'kml_duplicate_placemark_card.dart';

/// One duplicate-ID group: the shared ID header plus every conflicting
/// placemark laid out side by side for comparison (PLAN.md Phase 4).
class KmlDuplicateGroupCard extends StatelessWidget {
  const KmlDuplicateGroupCard({super.key, required this.group});

  final DuplicateIdGroup group;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Container(
      padding: EdgeInsets.all(rw(16)),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(rr(12)),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.content_copy_rounded, size: 16, color: AppColors.red200),
              horizontalSpacing(8),
              Text(
                'kml_duplicates.id_label'.tr(namedArgs: {'id': group.title}),
                style: AppTextStyles.font16SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          verticalSpacing(12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final placemark in group.placemarks)
                  Padding(
                    padding: EdgeInsets.only(
                      right: placemark == group.placemarks.last ? 0 : rw(12),
                    ),
                    child: SizedBox(
                      width: rw(280),
                      child: KmlDuplicatePlacemarkCard(placemark: placemark),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
