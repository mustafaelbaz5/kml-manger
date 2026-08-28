import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/extensions/context_ext.dart';
import '../../editing/cubit/edit_session_cubit.dart';
import '../../editing/cubit/edit_session_state.dart';
import 'kml_duplicates_screen.dart';

/// AppBar action: badge showing the current duplicate-ID group count,
/// opens the Phase 4 comparison screen.
class KmlDuplicatesButton extends StatelessWidget {
  const KmlDuplicatesButton({super.key});

  @override
  Widget build(final BuildContext context) {
    final editSessionCubit = context.watch<EditSessionCubit>();

    return BlocBuilder<EditSessionCubit, EditSessionState>(
      builder: (final context, final _) {
        final groupCount = editSessionCubit.duplicateIdGroups().length;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: const Icon(Icons.content_copy_rounded),
              color: context.customColors.iconSecondary,
              onPressed: () => context.push(
                BlocProvider.value(
                  value: editSessionCubit,
                  child: const KmlDuplicatesScreen(),
                ),
              ),
            ),
            if (groupCount > 0)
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
                    '$groupCount',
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
