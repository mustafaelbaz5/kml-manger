import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../settings/cubit/kml_settings_cubit.dart';

class KmlSettingsDialog extends StatefulWidget {
  const KmlSettingsDialog({super.key});

  @override
  State<KmlSettingsDialog> createState() => _KmlSettingsDialogState();
}

class _KmlSettingsDialogState extends State<KmlSettingsDialog> {
  late final TextEditingController _gapController;
  late final TextEditingController _overlapController;

  @override
  void initState() {
    super.initState();
    final state = context.read<KmlSettingsCubit>().state;
    _gapController = TextEditingController(text: '${state.gapThresholdMeters}');
    _overlapController = TextEditingController(
      text: '${state.overlapThresholdSquareMeters}',
    );
  }

  @override
  void dispose() {
    _gapController.dispose();
    _overlapController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        'kml_settings.title'.tr(),
        style: AppTextStyles.font18SemiBold.copyWith(color: colors.textPrimary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'kml_settings.description'.tr(),
            style: AppTextStyles.font12Regular.copyWith(
              color: colors.textSecondary,
            ),
          ),
          verticalSpacing(16),
          _ThresholdField(
            label: 'kml_settings.gap_threshold'.tr(),
            suffix: 'm',
            controller: _gapController,
          ),
          verticalSpacing(12),
          _ThresholdField(
            label: 'kml_settings.overlap_threshold'.tr(),
            suffix: 'm²',
            controller: _overlapController,
          ),
        ],
      ),
      actions: [
        CustomTextButton.text(
          text: 'app_dialogs.close'.tr(),
          onPressed: () => Navigator.of(context).pop(),
        ),
        CustomTextButton(
          text: 'kml_settings.save'.tr(),
          isFullWidth: false,
          size: CustomButtonSize.small,
          onPressed: _save,
        ),
      ],
    );
  }

  void _save() {
    final gap = double.tryParse(_gapController.text);
    final overlap = double.tryParse(_overlapController.text);
    final cubit = context.read<KmlSettingsCubit>();
    if (gap != null) cubit.updateGapThreshold(gap);
    if (overlap != null) cubit.updateOverlapThreshold(overlap);
    Navigator.of(context).pop();
  }
}

class _ThresholdField extends StatelessWidget {
  const _ThresholdField({
    required this.label,
    required this.suffix,
    required this.controller,
  });

  final String label;
  final String suffix;
  final TextEditingController controller;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.font12Regular.copyWith(color: colors.textSecondary),
        ),
        verticalSpacing(4),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          style: AppTextStyles.font14Regular.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            suffixText: suffix,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(rr(8)),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
        ),
      ],
    );
  }
}
