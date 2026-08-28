import 'package:equatable/equatable.dart';

import 'placemark.dart';

/// A set of placemarks currently sharing the same effective title/ID —
/// PLAN.md Phase 4's unit of comparison.
class DuplicateIdGroup extends Equatable {
  final String title;
  final List<Placemark> placemarks;

  const DuplicateIdGroup({required this.title, required this.placemarks});

  @override
  List<Object?> get props => [title, placemarks];
}
