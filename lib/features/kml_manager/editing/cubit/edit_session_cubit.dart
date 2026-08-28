import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../data/kml_repository.dart';
import '../../data/models/duplicate_id_group.dart';
import '../../data/models/geometry_issue.dart';
import '../../data/models/kml_analysis.dart';
import '../../data/models/kml_export_result.dart';
import '../../data/models/placemark.dart';
import '../models/approved_geometry_fix.dart';
import '../models/change_log_entry.dart';
import '../models/placemark_edit.dart';
import 'edit_session_state.dart';

/// Holds every pending, in-memory edit against the original analysis for
/// this session — never touches the source KML. Edits are applied only
/// when the user exports (Phase 8). Every change is appended to a log for
/// the pre-export "what changed" report (PLAN.md Phase 5).
class EditSessionCubit extends Cubit<EditSessionState> {
  EditSessionCubit({
    required final KmlAnalysis analysis,
    required final KmlRepository repository,
    required final String sourceFilePath,
  })  : _analysis = analysis,
        _repository = repository,
        _sourceFilePath = sourceFilePath,
        super(EditSessionState.initial());

  final KmlAnalysis _analysis;
  final KmlRepository _repository;
  final String _sourceFilePath;

  // ─── Metadata editing (Phase 5) ───────────────────────────────────────

  /// The title a placemark will actually export with: the pending edit if
  /// one exists, otherwise its original title.
  String effectiveTitle(final Placemark placemark) {
    final edit = state.editFor(placemark.index);
    return edit?.title ?? placemark.rawTitle;
  }

  /// True if [newTitle] would collide with any other placemark's effective
  /// title (edited or original) — used to block a would-be new duplicate.
  bool wouldCreateDuplicate(final int placemarkIndex, final String newTitle) {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return false;

    for (final placemark in _analysis.placemarks) {
      if (placemark.index == placemarkIndex) continue;
      if (effectiveTitle(placemark).trim() == trimmed) return true;
    }
    return false;
  }

  /// Groups every placemark by its current effective title where two or
  /// more placemarks share it — PLAN.md Phase 4's duplicate comparison
  /// list. Recomputed live, so resolving one drops it from the list.
  List<DuplicateIdGroup> duplicateIdGroups() {
    final byTitle = <String, List<Placemark>>{};
    for (final placemark in _analysis.placemarks) {
      final title = effectiveTitle(placemark).trim();
      if (title.isEmpty) continue;
      byTitle.putIfAbsent(title, () => []).add(placemark);
    }

    return byTitle.entries
        .where((final entry) => entry.value.length > 1)
        .map((final entry) => DuplicateIdGroup(title: entry.key, placemarks: entry.value))
        .toList();
  }

  /// Attempts to set a new title for [placemark]. Returns false (no-op) if
  /// the new title would create a duplicate — callers should surface that
  /// to the user rather than silently applying it.
  bool updateTitle(final Placemark placemark, final String newTitle) {
    final trimmed = newTitle.trim();
    if (wouldCreateDuplicate(placemark.index, trimmed)) return false;

    final oldValue = effectiveTitle(placemark);
    if (oldValue == trimmed) return true;

    final existingEdit = state.editFor(placemark.index) ??
        PlacemarkEdit(placemarkIndex: placemark.index);
    final updatedEdit = existingEdit.copyWith(title: trimmed);

    _applyEdit(updatedEdit);
    _appendLog(
      ChangeLogEntry(
        placemarkIndex: placemark.index,
        placemarkTitleAtEditTime: oldValue,
        field: 'title',
        oldValue: oldValue,
        newValue: trimmed,
      ),
    );
    return true;
  }

  void updateDescriptionField(
    final Placemark placemark,
    final String fieldKey,
    final String? newValue,
  ) {
    final existingEdit = state.editFor(placemark.index) ??
        PlacemarkEdit(placemarkIndex: placemark.index);
    final oldValue = existingEdit.descriptionFieldOverrides?[fieldKey];

    final updatedOverrides = {
      ...?existingEdit.descriptionFieldOverrides,
      fieldKey: newValue,
    };
    final updatedEdit = existingEdit.copyWith(
      descriptionFieldOverrides: updatedOverrides,
    );

    _applyEdit(updatedEdit);
    _appendLog(
      ChangeLogEntry(
        placemarkIndex: placemark.index,
        placemarkTitleAtEditTime: effectiveTitle(placemark),
        field: 'description.$fieldKey',
        oldValue: oldValue,
        newValue: newValue,
      ),
    );
  }

  void _applyEdit(final PlacemarkEdit edit) {
    final updatedEdits = {...state.edits, edit.placemarkIndex: edit};
    emit(state.copyWith(edits: updatedEdits));
  }

  void _appendLog(final ChangeLogEntry entry) {
    emit(state.copyWith(changeLog: [...state.changeLog, entry]));
  }

  // ─── Geometry fix review (Phase 7) ────────────────────────────────────

  Future<void> approveGeometryFix({
    required final GeometryIssue issue,
    required final int placemarkIndex,
    required final List<LatLng> newOuterRing,
  }) async {
    final placemark = _analysis.placemarks.firstWhere(
      (final p) => p.index == placemarkIndex,
    );
    final oldRing = placemark.coordinates?.first ?? const <LatLng>[];

    final updatedFixes = {
      ...state.approvedGeometryFixes,
      placemarkIndex: ApprovedGeometryFix(
        placemarkIndex: placemarkIndex,
        newOuterRing: newOuterRing,
      ),
    };
    emit(state.copyWith(approvedGeometryFixes: updatedFixes));
    _appendLog(
      ChangeLogEntry(
        placemarkIndex: placemarkIndex,
        placemarkTitleAtEditTime: effectiveTitle(placemark),
        field: 'geometry.${issue.kind}',
        oldValue: '${oldRing.length} points',
        newValue: '${newOuterRing.length} points (snapped)',
      ),
    );
  }

  void rejectGeometryFix(final int placemarkIndex) {
    final updatedFixes = {...state.approvedGeometryFixes}..remove(placemarkIndex);
    emit(state.copyWith(approvedGeometryFixes: updatedFixes));
  }

  // ─── Export (Phase 8) ─────────────────────────────────────────────────

  Future<KmlExportResult> export() {
    return _repository.exportKml(
      originalFile: File(_sourceFilePath),
      edits: state.edits.values.toList(),
      geometryFixes: state.approvedGeometryFixes.values.toList(),
    );
  }
}
