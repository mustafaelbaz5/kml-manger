import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/extensions/context_ext.dart';
import '../../editing/cubit/edit_session_cubit.dart';
import '../../editing/cubit/edit_session_state.dart';
import 'kml_change_log_dialog.dart';

/// AppBar action: badge showing the pending-edit count, opens the change
/// log / export dialog (Phase 5 change log + Phase 8 export entry point).
class KmlChangeLogButton extends StatelessWidget {
  const KmlChangeLogButton({super.key});

  @override
  Widget build(final BuildContext context) {
    final editSessionCubit = context.watch<EditSessionCubit>();

    return BlocBuilder<EditSessionCubit, EditSessionState>(
      builder: (final context, final state) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: const Icon(Icons.fact_check_outlined),
              color: context.customColors.iconSecondary,
              onPressed: () => showDialog<void>(
                context: context,
                builder: (final _) => BlocProvider.value(
                  value: editSessionCubit,
                  child: const KmlChangeLogDialog(),
                ),
              ),
            ),
            if (state.changeLog.isNotEmpty)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    '${state.changeLog.length}',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
