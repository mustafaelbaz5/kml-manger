import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'geometry_metrics.dart';
import 'parsed_description.dart';

/// One of the problem categories a placemark can be flagged with, matching
/// the Python service's `problems` string values exactly.
class PlacemarkProblem {
  PlacemarkProblem._();

  static const String emptyTitle = 'empty_title';
  static const String uuidTitle = 'uuid_title';
  static const String arabicNameTitle = 'arabic_name_title';
  static const String duplicateId = 'duplicate_id';
  static const String noGeometry = 'no_geometry';
  static const String noDescription = 'no_description';
}

class Placemark extends Equatable {
  final int index;
  final String rawTitle;
  final String titleKind;
  final List<String> folderPath;
  final bool hasGeometry;
  final bool hasDescription;
  final List<String> problems;
  final bool isOk;
  final ParsedDescription description;
  final GeometryMetrics? geometryMetrics;

  /// Polygon rings in (lat, lng) order — outer boundary first, followed by
  /// any inner boundaries (holes). Null when the placemark has no geometry.
  final List<List<LatLng>>? coordinates;

  const Placemark({
    required this.index,
    required this.rawTitle,
    required this.titleKind,
    required this.folderPath,
    required this.hasGeometry,
    required this.hasDescription,
    required this.problems,
    required this.isOk,
    required this.description,
    required this.geometryMetrics,
    required this.coordinates,
  });

  factory Placemark.fromJson(final Map<String, dynamic> json) {
    return Placemark(
      index: json['index'] as int,
      rawTitle: json['raw_title'] as String? ?? '',
      titleKind: json['title_kind'] as String? ?? 'ambiguous',
      folderPath: (json['folder_path'] as List<dynamic>? ?? const [])
          .map((final e) => e as String)
          .toList(),
      hasGeometry: json['has_geometry'] as bool? ?? false,
      hasDescription: json['has_description'] as bool? ?? false,
      problems: (json['problems'] as List<dynamic>? ?? const [])
          .map((final e) => e as String)
          .toList(),
      isOk: json['is_ok'] as bool? ?? false,
      description: ParsedDescription.fromJson(
        json['description'] as Map<String, dynamic>? ?? const {},
      ),
      geometryMetrics: json['geometry_metrics'] == null
          ? null
          : GeometryMetrics.fromJson(
              json['geometry_metrics'] as Map<String, dynamic>,
            ),
      coordinates: _parseCoordinates(json['coordinates']),
    );
  }

  static List<List<LatLng>>? _parseCoordinates(final dynamic raw) {
    if (raw is! List) return null;
    return raw
        .map(
          (final ring) => (ring as List<dynamic>)
              .map(
                (final point) => LatLng(
                  (point as List<dynamic>)[1] as double,
                  point[0] as double,
                ),
              )
              .toList(),
        )
        .toList();
  }

  String get displayTitle => rawTitle.isEmpty ? '—' : rawTitle;

  @override
  List<Object?> get props => [
        index,
        rawTitle,
        titleKind,
        folderPath,
        hasGeometry,
        hasDescription,
        problems,
        isOk,
        description,
        geometryMetrics,
        coordinates,
      ];
}
