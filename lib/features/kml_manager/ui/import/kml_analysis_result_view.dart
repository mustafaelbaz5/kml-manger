import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../data/models/kml_analysis.dart';
import '../map/kml_workspace_screen.dart';
import '../shared/kml_problems_table.dart';
import '../shared/kml_statistics_grid.dart';

class KmlAnalysisResultView extends StatelessWidget {
  const KmlAnalysisResultView({
    super.key,
    required this.analysis,
    required this.sourceFilePath,
  });

  final KmlAnalysis analysis;
  final String sourceFilePath;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalSpacing(16),
          Row(
            children: [
              Expanded(
                child: Text(
                  analysis.fileName,
                  style: AppTextStyles.font16SemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              CustomTextButton.outlined(
                text: 'kml_map.view_on_map'.tr(),
                isFullWidth: false,
                size: CustomButtonSize.small,
                prefixIcon: const Icon(Icons.map_outlined),
                onPressed: () => context.push(
                  KmlWorkspaceScreen(
                    analysis: analysis,
                    sourceFilePath: sourceFilePath,
                  ),
                ),
              ),
            ],
          ),
          verticalSpacing(20),
          KmlStatisticsGrid(statistics: analysis.statistics),
          verticalSpacing(24),
          Text(
            'kml_import.problems_list_title'.tr(),
            style: AppTextStyles.font16SemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
          verticalSpacing(12),
          KmlProblemsTable(placemarks: analysis.placemarks),
          verticalSpacing(24),
        ],
      ),
    );
  }
}
