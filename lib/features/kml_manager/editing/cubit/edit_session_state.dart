import 'package:equatable/equatable.dart';

import '../models/approved_geometry_fix.dart';
import '../models/change_log_entry.dart';
import '../models/placemark_edit.dart';

class EditSessionState extends Equatable {
  final Map<int, PlacemarkEdit> edits;
  final List<ChangeLogEntry> changeLog;
  final Map<int, ApprovedGeometryFix> approvedGeometryFixes;

  const EditSessionState({
    required this.edits,
    required this.changeLog,
    required this.approvedGeometryFixes,
  });

  factory EditSessionState.initial() => const EditSessionState(
        edits: {},
        changeLog: [],
        approvedGeometryFixes: {},
      );

  PlacemarkEdit? editFor(final int placemarkIndex) => edits[placemarkIndex];

  bool get hasPendingEdits =>
      edits.values.any((final e) => !e.isEmpty) ||
      approvedGeometryFixes.isNotEmpty;

  EditSessionState copyWith({
    final Map<int, PlacemarkEdit>? edits,
    final List<ChangeLogEntry>? changeLog,
    final Map<int, ApprovedGeometryFix>? approvedGeometryFixes,
  }) {
    return EditSessionState(
      edits: edits ?? this.edits,
      changeLog: changeLog ?? this.changeLog,
      approvedGeometryFixes: approvedGeometryFixes ?? this.approvedGeometryFixes,
    );
  }

  @override
  List<Object?> get props => [edits, changeLog, approvedGeometryFixes];
}
