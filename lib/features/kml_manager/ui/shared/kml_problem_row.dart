import 'package:flutter/material.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/placemark.dart';
import 'kml_problem_category_meta.dart';

class KmlProblemRow extends StatelessWidget {
  const KmlProblemRow({
    super.key,
    required this.placemark,
    this.isSelected = false,
    this.onTap,
  });

  final Placemark placemark;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                placemark.displayTitle,
                style: AppTextStyles.font14SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            horizontalSpacing(8),
            Expanded(
              flex: 3,
              child: Wrap(
                spacing: rw(6),
                runSpacing: rh(6),
                children: [
                  for (final problem in placemark.problems)
                    _ProblemBadge(problemKey: problem),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProblemBadge extends StatelessWidget {
  const _ProblemBadge({required this.problemKey});

  final String problemKey;

  @override
  Widget build(final BuildContext context) {
    final color = KmlProblemCategoryMeta.colorFor(problemKey);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: rw(8), vertical: rh(4)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(rr(6)),
      ),
      child: Text(
        KmlProblemCategoryMeta.labelFor(problemKey),
        style: AppTextStyles.font12Regular.copyWith(color: color),
      ),
    );
  }
}
