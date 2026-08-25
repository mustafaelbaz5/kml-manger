import 'package:flutter/material.dart';

import '../../../themes/app_text_styles.dart';
import '../../../utils/extensions/context_ext.dart';
import '../../../utils/spacing.dart';

/// Generic stat tile: an icon, a big number/percent, and a label.
/// Reusable anywhere a dashboard needs a single-metric card.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String? subtitle;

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
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(rw(6)),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(rr(8)),
            ),
            child: Icon(icon, size: rf(18), color: accentColor),
          ),
          verticalSpacing(8),
          Text(
            value,
            style: AppTextStyles.font18Bold.copyWith(
              color: colors.textPrimary,
            ),
          ),
          verticalSpacing(2),
          Text(
            label,
            style: AppTextStyles.font12Regular.copyWith(
              color: colors.textSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            verticalSpacing(1),
            Text(
              subtitle!,
              style: AppTextStyles.font12Regular.copyWith(
                color: colors.textHint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
