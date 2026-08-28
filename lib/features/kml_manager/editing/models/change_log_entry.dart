import 'package:equatable/equatable.dart';

/// A single recorded change, for the pre-export "what changed" report
/// (PLAN.md Phase 5 §"كل تعديل يتسجل").
class ChangeLogEntry extends Equatable {
  final int placemarkIndex;
  final String placemarkTitleAtEditTime;
  final String field; // e.g. "title", "description.owner_name"
  final String? oldValue;
  final String? newValue;
  final DateTime timestamp;

  ChangeLogEntry({
    required this.placemarkIndex,
    required this.placemarkTitleAtEditTime,
    required this.field,
    required this.oldValue,
    required this.newValue,
    final DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  List<Object?> get props => [
        placemarkIndex,
        placemarkTitleAtEditTime,
        field,
        oldValue,
        newValue,
        timestamp,
      ];
}
