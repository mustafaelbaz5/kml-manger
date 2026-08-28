import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../data/models/placemark.dart';
import '../../editing/cubit/edit_session_cubit.dart';

/// Lets the user assign a new, non-conflicting ID to a placemark that lost
/// a duplicate-ID comparison (PLAN.md Phase 4) — reuses Phase 5's
/// EditSessionCubit.updateTitle so it's recorded like any other edit.
class KmlNewIdDialog extends StatefulWidget {
  const KmlNewIdDialog({super.key, required this.placemark});

  final Placemark placemark;

  @override
  State<KmlNewIdDialog> createState() => _KmlNewIdDialogState();
}

class _KmlNewIdDialogState extends State<KmlNewIdDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save(final BuildContext context) {
    final cubit = context.read<EditSessionCubit>();
    final success = cubit.updateTitle(widget.placemark, _controller.text);
    if (!success) {
      setState(() => _errorText = 'kml_editing.duplicate_id_error'.tr());
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final oldId = context.read<EditSessionCubit>().effectiveTitle(widget.placemark);

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        'kml_duplicates.assign_new_id'.tr(),
        style: AppTextStyles.font18SemiBold.copyWith(color: colors.textPrimary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'kml_duplicates.old_id_reference'.tr(namedArgs: {'id': oldId}),
                  style: AppTextStyles.font12Regular.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 16),
                onPressed: () => Clipboard.setData(ClipboardData(text: oldId)),
                tooltip: 'kml_duplicates.copy_old_id'.tr(),
              ),
            ],
          ),
          verticalSpacing(8),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'kml_duplicates.new_id_label'.tr(),
              errorText: _errorText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(rr(8)),
              ),
            ),
            onChanged: (final _) {
              if (_errorText != null) setState(() => _errorText = null);
            },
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
          onPressed: () => _save(context),
        ),
      ],
    );
  }
}
