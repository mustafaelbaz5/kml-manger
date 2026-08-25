import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import 'kml_problem_category_meta.dart';

class KmlProblemsFilterBar extends StatelessWidget {
  const KmlProblemsFilterBar({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: onSearchChanged,
          style: AppTextStyles.font14Regular.copyWith(
            color: colors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'kml_import.search_hint'.tr(),
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(rr(10)),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
        ),
        verticalSpacing(12),
        Wrap(
          spacing: rw(8),
          runSpacing: rh(8),
          children: [
            _CategoryChip(
              label: 'kml_import.filter_all'.tr(),
              isSelected: selectedCategory == null,
              color: AppColors.primary200,
              onTap: () => onCategorySelected(null),
            ),
            for (final key in KmlProblemCategoryMeta.orderedKeys)
              _CategoryChip(
                label: KmlProblemCategoryMeta.labelFor(key),
                isSelected: selectedCategory == key,
                color: KmlProblemCategoryMeta.colorFor(key),
                onTap: () => onCategorySelected(key),
              ),
          ],
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: rw(12), vertical: rh(6)),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(rr(20)),
          border: Border.all(color: isSelected ? color : context.customColors.border),
        ),
        child: Text(
          label,
          style: AppTextStyles.font12Regular.copyWith(
            color: isSelected ? color : context.customColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
