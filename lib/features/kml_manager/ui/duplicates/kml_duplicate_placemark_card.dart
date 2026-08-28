import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../data/models/placemark.dart';
import '../../editing/cubit/edit_session_cubit.dart';
import 'kml_new_id_dialog.dart';

/// One side of a duplicate-ID comparison: the placemark's parsed
/// description plus a "needs a new ID" action that opens an editor
/// pre-filled with the old ID as reference (PLAN.md Phase 4).
class KmlDuplicatePlacemarkCard extends StatelessWidget {
  const KmlDuplicatePlacemarkCard({super.key, required this.placemark});

  final Placemark placemark;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final description = placemark.description;

    return Container(
      padding: EdgeInsets.all(rw(12)),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(rr(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            description.ownerName ?? 'kml_detail.owner_name'.tr(),
            style: AppTextStyles.font14SemiBold.copyWith(
              color: colors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          verticalSpacing(6),
          _fieldRow(context, 'kml_detail.basin_name'.tr(), description.basinName),
          _fieldRow(context, 'kml_detail.land_number'.tr(), description.landNumber),
          _fieldRow(
            context,
            'kml_detail.association_name'.tr(),
            description.associationName,
          ),
          verticalSpacing(12),
          CustomTextButton.outlined(
            text: 'kml_duplicates.assign_new_id'.tr(),
            size: CustomButtonSize.small,
            onPressed: () => _openNewIdDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _fieldRow(
    final BuildContext context,
    final String label,
    final String? value,
  ) {
    final colors = context.customColors;
    return Padding(
      padding: EdgeInsets.only(bottom: rh(4)),
      child: Text(
        '$label: ${value ?? '—'}',
        style: AppTextStyles.font12Regular.copyWith(color: colors.textSecondary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  void _openNewIdDialog(final BuildContext context) {
    final editSessionCubit = context.read<EditSessionCubit>();
    showDialog<void>(
      context: context,
      builder: (final _) => BlocProvider.value(
        value: editSessionCubit,
        child: KmlNewIdDialog(placemark: placemark),
      ),
    );
  }
}
