import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/placemark.dart';
import '../../editing/cubit/edit_session_cubit.dart';

/// Inline-editable title (Phase 5): tap the pencil to edit, Enter/blur to
/// commit. Blocks and warns on a would-be new duplicate ID rather than
/// silently applying it (CLAUDE.md §7 validation requirement).
class KmlEditableTitleField extends StatefulWidget {
  const KmlEditableTitleField({super.key, required this.placemark});

  final Placemark placemark;

  @override
  State<KmlEditableTitleField> createState() => _KmlEditableTitleFieldState();
}

class _KmlEditableTitleFieldState extends State<KmlEditableTitleField> {
  bool _isEditing = false;
  late TextEditingController _controller;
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

  void _startEditing(final String currentTitle) {
    _controller.text = currentTitle;
    setState(() {
      _isEditing = true;
      _errorText = null;
    });
  }

  void _commit(final EditSessionCubit cubit) {
    final success = cubit.updateTitle(widget.placemark, _controller.text);
    if (!success) {
      setState(() => _errorText = 'kml_editing.duplicate_id_error'.tr());
      return;
    }
    setState(() => _isEditing = false);
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final cubit = context.watch<EditSessionCubit>();
    final effectiveTitle = cubit.effectiveTitle(widget.placemark);
    final hasEdit = cubit.state.editFor(widget.placemark.index)?.title != null;

    if (!_isEditing) {
      return Row(
        children: [
          Expanded(
            child: Text(
              effectiveTitle.isEmpty ? '—' : effectiveTitle,
              style: AppTextStyles.font18SemiBold.copyWith(
                color: hasEdit ? AppColors.primary200 : colors.textPrimary,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            iconSize: 18,
            color: colors.iconSecondary,
            onPressed: () => _startEditing(effectiveTitle),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          style: AppTextStyles.font16SemiBold.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            errorText: _errorText,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(rr(8)),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
          onSubmitted: (final _) => _commit(cubit),
        ),
        verticalSpacing(6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => setState(() => _isEditing = false),
              child: Text('app_dialogs.close'.tr()),
            ),
            TextButton(
              onPressed: () => _commit(cubit),
              child: Text('kml_settings.save'.tr()),
            ),
          ],
        ),
      ],
    );
  }
}
