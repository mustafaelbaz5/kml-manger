import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/widgets/custom_text_button.dart';
import '../../../../core/widgets/ui/dialogs/app_dialogs.dart';
import '../../editing/cubit/edit_session_cubit.dart';

/// Triggers Phase 8 export: asks Python to build a corrected KML from the
/// pending edits/geometry fixes, then lets the user choose where to save
/// it — the original file is never touched, only ever read.
class KmlExportButton extends StatefulWidget {
  const KmlExportButton({super.key});

  @override
  State<KmlExportButton> createState() => _KmlExportButtonState();
}

class _KmlExportButtonState extends State<KmlExportButton> {
  bool _isExporting = false;

  Future<void> _export(final BuildContext context) async {
    final cubit = context.read<EditSessionCubit>();
    setState(() => _isExporting = true);

    try {
      final result = await cubit.export();
      final savePath = await FilePicker.saveFile(
        dialogTitle: 'kml_export.save_dialog_title'.tr(),
        fileName: result.fileName,
        type: FileType.custom,
        allowedExtensions: const ['kml'],
        bytes: result.kmlBytes,
      );

      if (!context.mounted) return;
      if (savePath == null) {
        setState(() => _isExporting = false);
        return;
      }

      Navigator.of(context).pop();
      await AppDialogs.showSuccess(
        context,
        message: 'kml_export.success_message'.tr(
          namedArgs: {'count': '${result.changedPlacemarkCount}'},
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      final message = error is Failure ? error.message : error.toString();
      await AppDialogs.showError(context, message: message);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(final BuildContext context) {
    return CustomTextButton(
      text: 'kml_export.export_button'.tr(),
      isFullWidth: false,
      size: CustomButtonSize.small,
      isLoading: _isExporting,
      prefixIcon: const Icon(Icons.file_download_outlined),
      onPressed: () => _export(context),
    );
  }
}
