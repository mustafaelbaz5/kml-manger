import 'package:equatable/equatable.dart';

import 'geometry_issue.dart';
import 'kml_statistics.dart';
import 'placemark.dart';

class KmlAnalysis extends Equatable {
  final String fileName;
  final KmlStatistics statistics;
  final List<Placemark> placemarks;
  final List<GeometryIssue> geometryIssues;

  const KmlAnalysis({
    required this.fileName,
    required this.statistics,
    required this.placemarks,
    required this.geometryIssues,
  });

  factory KmlAnalysis.fromJson(final Map<String, dynamic> json) {
    return KmlAnalysis(
      fileName: json['file_name'] as String? ?? '',
      statistics: KmlStatistics.fromJson(
        json['statistics'] as Map<String, dynamic>? ?? const {},
      ),
      placemarks: (json['placemarks'] as List<dynamic>? ?? const [])
          .map((final e) => Placemark.fromJson(e as Map<String, dynamic>))
          .toList(),
      geometryIssues: (json['geometry_issues'] as List<dynamic>? ?? const [])
          .map((final e) => GeometryIssue.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [fileName, statistics, placemarks, geometryIssues];
}
