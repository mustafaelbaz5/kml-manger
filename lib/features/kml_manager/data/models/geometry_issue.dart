import 'package:equatable/equatable.dart';

class GeometryIssueKind {
  GeometryIssueKind._();

  static const String invalidGeometry = 'invalid_geometry';
  static const String selfIntersection = 'self_intersection';
  static const String gap = 'gap';
  static const String overlap = 'overlap';
  static const String nearDuplicate = 'near_duplicate';
}

class GeometryIssueSeverity {
  GeometryIssueSeverity._();

  static const String small = 'small';
  static const String large = 'large';
}

class GeometryIssue extends Equatable {
  final String kind;
  final List<int> placemarkIndices;
  final String severity;
  final double? distanceMeters;
  final double? areaSquareMeters;

  const GeometryIssue({
    required this.kind,
    required this.placemarkIndices,
    required this.severity,
    this.distanceMeters,
    this.areaSquareMeters,
  });

  factory GeometryIssue.fromJson(final Map<String, dynamic> json) {
    return GeometryIssue(
      kind: json['kind'] as String,
      placemarkIndices: (json['placemark_indices'] as List<dynamic>)
          .map((final e) => e as int)
          .toList(),
      severity: json['severity'] as String,
      distanceMeters: (json['distance_meters'] as num?)?.toDouble(),
      areaSquareMeters: (json['area_square_meters'] as num?)?.toDouble(),
    );
  }

  bool get isSmall => severity == GeometryIssueSeverity.small;

  @override
  List<Object?> get props => [
        kind,
        placemarkIndices,
        severity,
        distanceMeters,
        areaSquareMeters,
      ];
}
