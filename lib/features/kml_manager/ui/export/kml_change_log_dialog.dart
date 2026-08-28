import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../editing/cubit/edit_session_cubit.dart';
import '../../editing/cubit/edit_session_state.dart';
import 'kml_change_log_entry_row.dart';
import 'kml_export_button.dart';

/// Shows every recorded edit before export, per PLAN.md Phase 5's
/// "change report" requirement, plus the Phase 8 export trigger.
class KmlChangeLogDialog extends StatelessWidget {
  const KmlChangeLogDialog({super.key});

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        'kml_editing.change_log_title'.tr(),
        style: AppTextStyles.font18SemiBold.copyWith(color: colors.textPrimary),
      ),
      content: SizedBox(
        width: 420,
        child: BlocBuilder<EditSessionCubit, EditSessionState>(
          builder: (final context, final state) {
            if (state.changeLog.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: rh(24)),
                child: Text(
                  'kml_editing.no_changes'.tr(),
                  style: AppTextStyles.font14Regular.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              );
            }
            return SizedBox(
              height: 320,
              child: ListView.builder(
                itemCount: state.changeLog.length,
                itemBuilder: (final context, final index) =>
                    KmlChangeLogEntryRow(entry: state.changeLog[index]),
              ),
            );
          },
        ),
      ),
      actions: [
        CustomTextButton.text(
          text: 'app_dialogs.close'.tr(),
          onPressed: () => Navigator.of(context).pop(),
        ),
        const KmlExportButton(),
      ],
    );
  }
}
