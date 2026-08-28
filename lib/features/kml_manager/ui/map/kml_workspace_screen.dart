import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/utils/extensions/context_ext.dart';
import '../../../../core/utils/spacing.dart';
import '../../data/kml_repository.dart';
import '../../data/models/geometry_issue.dart';
import '../../data/models/kml_analysis.dart';
import '../../data/models/placemark.dart';
import '../../editing/cubit/edit_session_cubit.dart';
import '../duplicates/kml_duplicates_button.dart';
import '../export/kml_change_log_button.dart';
import 'kml_map_legend.dart';
import 'kml_map_polygon_layer.dart';
import 'kml_polygon_detail_panel.dart';
import 'kml_workspace_side_panel.dart';

/// Phase 3/6 workspace: map + statistics/problems/geometry-QC panel side by
/// side, sharing a single selection state so tapping any of them drives the
/// others (table row -> map focus, map tap -> detail panel, issue -> map focus).
class KmlWorkspaceScreen extends StatefulWidget {
  const KmlWorkspaceScreen({
    super.key,
    required this.analysis,
    required this.sourceFilePath,
  });

  final KmlAnalysis analysis;
  final String sourceFilePath;

  @override
  State<KmlWorkspaceScreen> createState() => _KmlWorkspaceScreenState();
}

class _KmlWorkspaceScreenState extends State<KmlWorkspaceScreen> {
  final MapController _mapController = MapController();
  final LayerHitNotifier<int> _hitNotifier = ValueNotifier(null);
  Placemark? _selectedPlacemark;
  GeometryIssue? _selectedIssue;

  List<Placemark> get _placemarksWithGeometry => widget.analysis.placemarks
      .where((final p) => p.coordinates != null && p.coordinates!.isNotEmpty)
      .toList();

  @override
  void initState() {
    super.initState();
    _hitNotifier.addListener(_onMapHit);
  }

  @override
  void dispose() {
    _hitNotifier.removeListener(_onMapHit);
    _hitNotifier.dispose();
    super.dispose();
  }

  void _onMapHit() {
    final hit = _hitNotifier.value;
    if (hit == null || hit.hitValues.isEmpty) return;
    final index = hit.hitValues.first;
    final placemark = widget.analysis.placemarks.firstWhere(
      (final p) => p.index == index,
    );
    _selectPlacemark(placemark, moveMap: false);
  }

  void _selectPlacemark(final Placemark placemark, {required final bool moveMap}) {
    setState(() {
      _selectedPlacemark = placemark;
      _selectedIssue = null;
    });
    if (moveMap && placemark.coordinates != null) {
      _fitBounds(LatLngBounds.fromPoints(placemark.coordinates!.first));
    }
  }

  void _selectIssue(final GeometryIssue issue) {
    setState(() {
      _selectedIssue = issue;
      _selectedPlacemark = null;
    });

    final points = <LatLng>[
      for (final index in issue.placemarkIndices)
        for (final p in widget.analysis.placemarks)
          if (p.index == index && p.coordinates != null)
            ...p.coordinates!.first,
    ];
    if (points.isNotEmpty) _fitBounds(LatLngBounds.fromPoints(points));
  }

  void _fitBounds(final LatLngBounds bounds) {
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(80)),
    );
  }

  @override
  Widget build(final BuildContext context) {
    final colors = context.customColors;

    return BlocProvider(
      create: (final _) => EditSessionCubit(
        analysis: widget.analysis,
        repository: getIt<KmlRepository>(),
        sourceFilePath: widget.sourceFilePath,
      ),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(widget.analysis.fileName),
          backgroundColor: colors.background,
          elevation: 0,
          actions: const [
            KmlDuplicatesButton(),
            KmlChangeLogButton(),
            SizedBox(width: 8),
          ],
        ),
        body: Row(
          children: [
            Expanded(flex: 3, child: _buildMap()),
            if (_selectedPlacemark != null)
              SizedBox(
                width: rw(340),
                child: KmlPolygonDetailPanel(
                  placemark: _selectedPlacemark!,
                  onClose: () => setState(() => _selectedPlacemark = null),
                ),
              ),
            Expanded(
              flex: 2,
              child: KmlWorkspaceSidePanel(
                analysis: widget.analysis,
                selectedPlacemarkIndex: _selectedPlacemark?.index,
                onPlacemarkSelected: (final placemark) =>
                    _selectPlacemark(placemark, moveMap: true),
                selectedIssue: _selectedIssue,
                onIssueSelected: _selectIssue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    final placemarks = _placemarksWithGeometry;
    final bounds = _computeBounds(placemarks);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCameraFit: bounds == null
                ? null
                : CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(48)),
            initialCenter: bounds == null ? const LatLng(30.0, 31.0) : bounds.center,
            initialZoom: bounds == null ? 6 : 14,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://server.arcgisonline.com/ArcGIS/rest/services/'
                  'World_Imagery/MapServer/tile/{z}/{y}/{x}',
              userAgentPackageName: 'com.kml_manger.app',
            ),
            KmlMapPolygonLayer(
              placemarks: placemarks,
              hitNotifier: _hitNotifier,
              selectedIndex: _selectedPlacemark?.index,
              highlightedIndices: _selectedIssue?.placemarkIndices ?? const [],
            ),
          ],
        ),
        const Positioned(top: 16, right: 16, child: KmlMapLegend()),
      ],
    );
  }

  LatLngBounds? _computeBounds(final List<Placemark> placemarks) {
    final points = <LatLng>[
      for (final p in placemarks) for (final ring in p.coordinates!) ...ring,
    ];
    if (points.isEmpty) return null;
    return LatLngBounds.fromPoints(points);
  }
}
