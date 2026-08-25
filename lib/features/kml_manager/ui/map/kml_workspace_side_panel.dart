import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/models/geometry_issue.dart';
import '../../data/models/kml_analysis.dart';
import '../../data/models/placemark.dart';
import '../shared/kml_geometry_issues_list.dart';
import '../shared/kml_problems_table.dart';
import '../shared/kml_statistics_grid.dart';

/// Tabbed sidebar for the workspace screen: statistics + attribute problems
/// on one tab, geometry QC issues (Phase 6) on the other.
class KmlWorkspaceSidePanel extends StatefulWidget {
  const KmlWorkspaceSidePanel({
    super.key,
    required this.analysis,
    required this.selectedPlacemarkIndex,
    required this.onPlacemarkSelected,
    required this.selectedIssue,
    required this.onIssueSelected,
  });

  final KmlAnalysis analysis;
  final int? selectedPlacemarkIndex;
  final ValueChanged<Placemark> onPlacemarkSelected;
  final GeometryIssue? selectedIssue;
  final ValueChanged<GeometryIssue> onIssueSelected;

  @override
  State<KmlWorkspaceSidePanel> createState() => _KmlWorkspaceSidePanelState();
}

class _KmlWorkspaceSidePanelState extends State<KmlWorkspaceSidePanel>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(left: BorderSide(color: colors.border)),
      ),
      child: Column(
        children: [
          KmlStatisticsGrid(statistics: widget.analysis.statistics),
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: 'kml_import.problems_list_title'.tr()),
              Tab(text: 'kml_geometry_qc.title'.tr()),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.all(rw(16)),
                  child: KmlProblemsTable(
                    placemarks: widget.analysis.placemarks,
                    selectedIndex: widget.selectedPlacemarkIndex,
                    onPlacemarkSelected: widget.onPlacemarkSelected,
                  ),
                ),
                SingleChildScrollView(
                  padding: EdgeInsets.all(rw(16)),
                  child: KmlGeometryIssuesList(
                    issues: widget.analysis.geometryIssues,
                    placemarks: widget.analysis.placemarks,
                    selectedIssue: widget.selectedIssue,
                    onIssueSelected: widget.onIssueSelected,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
