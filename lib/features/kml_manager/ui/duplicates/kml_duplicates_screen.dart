import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../editing/cubit/edit_session_cubit.dart';
import '../../editing/cubit/edit_session_state.dart';
import 'kml_duplicate_group_card.dart';

/// Phase 4 — Duplicate ID Resolution: every placemark group currently
/// sharing the same effective ID, side by side, so the user can compare
/// and decide which one keeps the ID vs which needs a new one.
class KmlDuplicatesScreen extends StatelessWidget {
  const KmlDuplicatesScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final editSessionCubit = context.watch<EditSessionCubit>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('kml_duplicates.title'.tr()),
        backgroundColor: colors.background,
        elevation: 0,
      ),
      body: BlocBuilder<EditSessionCubit, EditSessionState>(
        builder: (final context, final _) {
          final groups = editSessionCubit.duplicateIdGroups();

          if (groups.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(rw(24)),
                child: Text(
                  'kml_duplicates.none_remaining'.tr(),
                  style: AppTextStyles.font14Regular.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.all(rw(16)),
            itemCount: groups.length,
            separatorBuilder: (final context, final index) => verticalSpacing(16),
            itemBuilder: (final context, final index) =>
                KmlDuplicateGroupCard(group: groups[index]),
          );
        },
      ),
    );
  }
}
