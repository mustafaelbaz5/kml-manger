import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/ui/cards/stat_card.dart';
import '../../data/models/kml_statistics.dart';
import 'kml_problem_category_meta.dart';

class KmlStatisticsGrid extends StatelessWidget {
  const KmlStatisticsGrid({super.key, required this.statistics});

  final KmlStatistics statistics;

  @override
  Widget build(final BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: rh(12),
      crossAxisSpacing: rw(12),
      childAspectRatio: 0.95,
      children: [
        StatCard(
          label: 'kml_import.stats.total'.tr(),
          value: '${statistics.total}',
          icon: Icons.layers_outlined,
          accentColor: AppColors.primary200,
        ),
        StatCard(
          label: 'kml_import.stats.ok'.tr(),
          value: '${statistics.okCount}',
          subtitle: '${statistics.okPercent}%',
          icon: Icons.check_circle_outline_rounded,
          accentColor: AppColors.green200,
        ),
        for (final key in KmlProblemCategoryMeta.orderedKeys)
          StatCard(
            label: KmlProblemCategoryMeta.labelFor(key),
            value: '${statistics.problemFor(key).count}',
            subtitle: '${statistics.problemFor(key).percent}%',
            icon: KmlProblemCategoryMeta.iconFor(key),
            accentColor: KmlProblemCategoryMeta.colorFor(key),
          ),
      ],
    );
  }
}
