import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import '../../data/models/placemark.dart';

/// Display metadata (label key + icon + color) for each problem category,
/// keyed by the exact string values the Python service returns.
class KmlProblemCategoryMeta {
  KmlProblemCategoryMeta._();

  static const List<String> orderedKeys = [
    PlacemarkProblem.emptyTitle,
    PlacemarkProblem.uuidTitle,
    PlacemarkProblem.arabicNameTitle,
    PlacemarkProblem.duplicateId,
    PlacemarkProblem.noGeometry,
    PlacemarkProblem.noDescription,
  ];

  static String labelFor(final String key) =>
      'kml_import.problem_categories.$key'.tr();

  static IconData iconFor(final String key) => switch (key) {
        PlacemarkProblem.emptyTitle => Icons.label_off_outlined,
        PlacemarkProblem.uuidTitle => Icons.fingerprint_rounded,
        PlacemarkProblem.arabicNameTitle => Icons.translate_rounded,
        PlacemarkProblem.duplicateId => Icons.content_copy_rounded,
        PlacemarkProblem.noGeometry => Icons.crop_free_rounded,
        PlacemarkProblem.noDescription => Icons.description_outlined,
        _ => Icons.error_outline_rounded,
      };

  static Color colorFor(final String key) => switch (key) {
        PlacemarkProblem.emptyTitle => AppColors.amber200,
        PlacemarkProblem.uuidTitle => AppColors.blue200,
        PlacemarkProblem.arabicNameTitle => AppColors.secondary200,
        PlacemarkProblem.duplicateId => AppColors.red200,
        PlacemarkProblem.noGeometry => AppColors.red300,
        PlacemarkProblem.noDescription => AppColors.amber300,
        _ => AppColors.grey400,
      };
}
