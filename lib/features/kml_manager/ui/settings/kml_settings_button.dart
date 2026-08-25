import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/extensions/context_ext.dart';
import '../../settings/cubit/kml_settings_cubit.dart';
import 'kml_settings_dialog.dart';

class KmlSettingsButton extends StatelessWidget {
  const KmlSettingsButton({super.key});

  @override
  Widget build(final BuildContext context) {
    final settingsCubit = context.read<KmlSettingsCubit>();

    return IconButton(
      icon: const Icon(Icons.tune_rounded),
      color: context.customColors.iconSecondary,
      onPressed: () => showDialog<void>(
        context: context,
        builder: (final _) => BlocProvider.value(
          value: settingsCubit,
          child: const KmlSettingsDialog(),
        ),
      ),
    );
  }
}
