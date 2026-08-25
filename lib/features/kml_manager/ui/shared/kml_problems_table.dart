import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/themes/app_text_styles.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/placemark.dart';
import 'kml_problem_row.dart';
import 'kml_problems_filter_bar.dart';

class KmlProblemsTable extends StatefulWidget {
  const KmlProblemsTable({
    super.key,
    required this.placemarks,
    this.selectedIndex,
    this.onPlacemarkSelected,
  });

  final List<Placemark> placemarks;
  final int? selectedIndex;
  final ValueChanged<Placemark>? onPlacemarkSelected;

  @override
  State<KmlProblemsTable> createState() => _KmlProblemsTableState();
}

class _KmlProblemsTableState extends State<KmlProblemsTable> {
  String _searchQuery = '';
  String? _selectedCategory;

  List<Placemark> get _problemPlacemarks =>
      widget.placemarks.where((final p) => !p.isOk).toList();

  List<Placemark> get _filtered {
    return _problemPlacemarks.where((final p) {
      final matchesSearch = _searchQuery.isEmpty ||
          p.displayTitle.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == null || p.problems.contains(_selectedCategory);
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;
    final filtered = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KmlProblemsFilterBar(
          searchQuery: _searchQuery,
          onSearchChanged: (final value) => setState(() => _searchQuery = value),
          selectedCategory: _selectedCategory,
          onCategorySelected: (final value) =>
              setState(() => _selectedCategory = value),
        ),
        verticalSpacing(12),
        if (filtered.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: rh(32)),
            child: Center(
              child: Text(
                'kml_import.no_problems_found'.tr(),
                style: AppTextStyles.font14Regular.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(rr(12)),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                for (final placemark in filtered)
                  KmlProblemRow(
                    placemark: placemark,
                    isSelected: placemark.index == widget.selectedIndex,
                    onTap: widget.onPlacemarkSelected == null
                        ? null
                        : () => widget.onPlacemarkSelected!(placemark),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
