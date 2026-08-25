import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';

class KmlMapLegend extends StatelessWidget {
  const KmlMapLegend({super.key});

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: rw(12), vertical: rh(10)),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(rr(10)),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _LegendRow(color: AppColors.green300, label: 'kml_map.legend_ok'.tr()),
          verticalSpacing(6),
          _LegendRow(
            color: AppColors.red300,
            label: 'kml_map.legend_problem'.tr(),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(final BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: rw(12),
          height: rw(12),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        horizontalSpacing(6),
        Text(
          label,
          style: AppTextStyles.font12Regular.copyWith(
            color: context.customColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
