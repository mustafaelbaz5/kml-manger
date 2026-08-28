import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kml_manger_app/core/di/dependency_injection.dart';
import 'package:kml_manger_app/core/utils/extensions/context_ext.dart';
import 'package:kml_manger_app/core/utils/spacing.dart';
import 'package:kml_manger_app/core/widgets/ui/loaders/overlay_loader.dart';
import 'package:kml_manger_app/features/kml_manager/cubit/kml_import_cubit.dart';
import 'package:kml_manger_app/features/kml_manager/cubit/kml_import_state.dart';
import 'package:kml_manger_app/features/kml_manager/data/kml_repository.dart';
import 'package:kml_manger_app/features/kml_manager/settings/cubit/kml_settings_cubit.dart';
import 'package:kml_manger_app/features/kml_manager/ui/import/kml_analysis_result_view.dart';
import 'package:kml_manger_app/features/kml_manager/ui/import/kml_import_dropzone.dart';
import 'package:kml_manger_app/features/kml_manager/ui/settings/kml_settings_button.dart';

class KmlImportScreen extends StatelessWidget {
  const KmlImportScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    return BlocProvider(
      create: (final _) => KmlSettingsCubit(),
      child: Builder(
        builder: (final context) => BlocProvider(
          create: (final _) => KmlImportCubit(
            repository: getIt<KmlRepository>(),
            serviceManager: getIt(),
            settingsCubit: context.read<KmlSettingsCubit>(),
          ),
          child: const _KmlImportView(),
        ),
      ),
    );
  }
}

class _KmlImportView extends StatelessWidget {
  const _KmlImportView();

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('kml_import.title'.tr()),
        backgroundColor: colors.background,
        elevation: 0,
        actions: const [KmlSettingsButton(), SizedBox(width: 8)],
      ),
      body: BlocBuilder<KmlImportCubit, KmlImportState>(
        builder: (final context, final state) {
          return OverlayLoader(
            isLoading: state.isLoading,
            message: state.status == KmlImportStatus.analyzing
                ? 'kml_import.analyzing'.tr()
                : null,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: rw(24)),
                child: state.status == KmlImportStatus.success &&
                        state.analysis != null &&
                        state.sourceFilePath != null
                    ? KmlAnalysisResultView(
                        analysis: state.analysis!,
                        sourceFilePath: state.sourceFilePath!,
                      )
                    : Column(
                        children: [
                          verticalSpacing(24),
                          const KmlImportDropzone(),
                          if (state.status == KmlImportStatus.failure)
                            _buildErrorMessage(context, state),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorMessage(
    final BuildContext context,
    final KmlImportState state,
  ) {
    final colors = context.customColors;
    return Padding(
      padding: EdgeInsets.only(top: rh(16)),
      child: Text(
        state.failure?.message ?? 'errors.unknown'.tr(),
        style: TextStyle(color: colors.error),
        textAlign: TextAlign.center,
      ),
    );
  }
}
