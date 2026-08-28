import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../../../core/widgets/ui/loaders/overlay_loader.dart';
import '../../data/kml_repository.dart';
import '../../data/models/geometry_fix_preview.dart';
import '../../data/models/geometry_issue.dart';
import '../../data/models/placemark.dart';
import '../../editing/cubit/edit_session_cubit.dart';
import 'kml_geometry_fix_map_preview.dart';

/// Before/after preview for a single fixable geometry issue, letting the
/// user explicitly approve or reject the proposed correction — nothing is
/// applied automatically for large-severity issues (CLAUDE.md §7).
class KmlGeometryFixDialog extends StatefulWidget {
  const KmlGeometryFixDialog({
    super.key,
    required this.issue,
    required this.placemarks,
  });

  final GeometryIssue issue;
  final List<Placemark> placemarks;

  @override
  State<KmlGeometryFixDialog> createState() => _KmlGeometryFixDialogState();
}

class _KmlGeometryFixDialogState extends State<KmlGeometryFixDialog> {
  late Future<GeometryFixPreview> _previewFuture;

  @override
  void initState() {
    super.initState();
    _previewFuture = _loadPreview();
  }

  Future<GeometryFixPreview> _loadPreview() async {
    final coordinatesByIndex = {
      for (final index in widget.issue.placemarkIndices)
        index: widget.placemarks
            .firstWhere((final p) => p.index == index)
            .coordinates!
            .first,
    };

    return getIt<KmlRepository>().previewGeometryFix(
      issue: widget.issue,
      coordinatesByIndex: coordinatesByIndex,
      gapThresholdMeters: widget.issue.distanceMeters ?? 0.05,
    );
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return AlertDialog(
      backgroundColor: colors.surface,
      title: Text(
        'kml_geometry_fix.title'.tr(),
        style: AppTextStyles.font18SemiBold.copyWith(color: colors.textPrimary),
      ),
      content: SizedBox(
        width: 480,
        height: 360,
        child: FutureBuilder<GeometryFixPreview>(
          future: _previewFuture,
          builder: (final context, final snapshot) {
            if (!snapshot.hasData) {
              return const OverlayLoader(isLoading: true, child: SizedBox.expand());
            }

            final preview = snapshot.data!;
            if (!preview.isFixable) {
              return Center(
                child: Text(
                  'kml_geometry_fix.not_fixable'.tr(),
                  style: AppTextStyles.font14Regular.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: KmlGeometryFixMapPreview(
                          label: 'kml_geometry_fix.before'.tr(),
                          ringsByIndex: preview.before,
                        ),
                      ),
                      horizontalSpacing(12),
                      Expanded(
                        child: KmlGeometryFixMapPreview(
                          label: 'kml_geometry_fix.after'.tr(),
                          ringsByIndex: preview.after,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        CustomTextButton.text(
          text: 'kml_geometry_fix.reject'.tr(),
          onPressed: () => Navigator.of(context).pop(),
        ),
        FutureBuilder<GeometryFixPreview>(
          future: _previewFuture,
          builder: (final context, final snapshot) {
            final preview = snapshot.data;
            return CustomTextButton(
              text: 'kml_geometry_fix.approve'.tr(),
              isFullWidth: false,
              size: CustomButtonSize.small,
              onPressed: preview == null || !preview.isFixable
                  ? null
                  : () => _approve(context, preview),
            );
          },
        ),
      ],
    );
  }

  Future<void> _approve(
    final BuildContext context,
    final GeometryFixPreview preview,
  ) async {
    final cubit = context.read<EditSessionCubit>();
    for (final entry in preview.after.entries) {
      await cubit.approveGeometryFix(
        issue: widget.issue,
        placemarkIndex: entry.key,
        newOuterRing: entry.value,
      );
    }
    if (context.mounted) Navigator.of(context).pop();
  }
}
