import 'package:flutter/material.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';

/// A titled key/value block in the polygon detail panel, e.g. "Location"
/// with rows for folder path, area, bounding box, etc.
class KmlPolygonDetailSection extends StatelessWidget {
  const KmlPolygonDetailSection({
    super.key,
    required this.title,
    required this.rows,
    this.emptyText,
  });

  final String title;
  final Map<String, String> rows;
  final String? emptyText;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.font14SemiBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        verticalSpacing(8),
        if (rows.isEmpty && emptyText != null)
          Text(
            emptyText!,
            style: AppTextStyles.font12Regular.copyWith(
              color: colors.textHint,
            ),
          )
        else
          for (final entry in rows.entries)
            Padding(
              padding: EdgeInsets.only(bottom: rh(6)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: rw(120),
                    child: Text(
                      entry.key,
                      style: AppTextStyles.font12Regular.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: AppTextStyles.font12Regular.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
