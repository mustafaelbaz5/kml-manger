import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'geometry_issue.dart';

class GeometryFixPreview extends Equatable {
  final GeometryIssue issue;
  final Map<int, List<LatLng>> before;
  final Map<int, List<LatLng>> after;
  final bool isFixable;

  const GeometryFixPreview({
    required this.issue,
    required this.before,
    required this.after,
    required this.isFixable,
  });

  factory GeometryFixPreview.fromJson(final Map<String, dynamic> json) {
    return GeometryFixPreview(
      issue: GeometryIssue.fromJson(json['issue'] as Map<String, dynamic>),
      before: _parseRings(json['before'] as Map<String, dynamic>),
      after: _parseRings(json['after'] as Map<String, dynamic>),
      isFixable: json['is_fixable'] as bool? ?? false,
    );
  }

  static Map<int, List<LatLng>> _parseRings(final Map<String, dynamic> json) {
    return json.map(
      (final key, final value) => MapEntry(
        int.parse(key),
        // outer ring only — [0] — matching how the map/export only track
        // the outer boundary today (no hole-editing in this phase).
        ((value as List<dynamic>).first as List<dynamic>)
            .map(
              (final point) => LatLng(
                (point as List<dynamic>)[1] as double,
                point[0] as double,
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  List<Object?> get props => [issue, before, after, isFixable];
}
