import 'package:flutter/material.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../editing/models/change_log_entry.dart';

class KmlChangeLogEntryRow extends StatelessWidget {
  const KmlChangeLogEntryRow({super.key, required this.entry});

  final ChangeLogEntry entry;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: rh(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${entry.placemarkTitleAtEditTime} — ${entry.field}',
            style: AppTextStyles.font14SemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
          verticalSpacing(2),
          Text(
            '${entry.oldValue ?? '—'} → ${entry.newValue ?? '—'}',
            style: AppTextStyles.font12Regular.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
