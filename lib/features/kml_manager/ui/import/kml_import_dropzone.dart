import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../cubit/kml_import_cubit.dart';

class KmlImportDropzone extends StatelessWidget {
  const KmlImportDropzone({super.key});

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: rh(48), horizontal: rw(24)),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(rr(16)),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.map_outlined,
            size: rf(56),
            color: AppColors.primary200,
          ),
          verticalSpacing(16),
          Text(
            'kml_import.dropzone_title'.tr(),
            style: AppTextStyles.font18SemiBold.copyWith(
              color: colors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          verticalSpacing(8),
          Text(
            'kml_import.dropzone_subtitle'.tr(),
            style: AppTextStyles.font14Regular.copyWith(
              color: colors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          verticalSpacing(24),
          CustomTextButton(
            text: 'kml_import.select_file'.tr(),
            isFullWidth: false,
            prefixIcon: const Icon(Icons.upload_file_rounded),
            onPressed: () => context.read<KmlImportCubit>().pickAndAnalyzeFile(),
          ),
        ],
      ),
    );
  }
}
