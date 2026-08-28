import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/errors/error_handler.dart';
import '../editing/models/approved_geometry_fix.dart';
import '../editing/models/placemark_edit.dart';
import 'models/geometry_fix_preview.dart';
import 'models/geometry_issue.dart';
import 'models/kml_analysis.dart';
import 'models/kml_export_result.dart';

abstract class KmlRepository {
  Future<KmlAnalysis> analyzeKmlFile(
    final File file, {
    required final double gapThresholdMeters,
    required final double overlapThresholdSquareMeters,
  });

  Future<GeometryFixPreview> previewGeometryFix({
    required final GeometryIssue issue,
    required final Map<int, List<LatLng>> coordinatesByIndex,
    required final double gapThresholdMeters,
  });

  Future<KmlExportResult> exportKml({
    required final File originalFile,
    required final List<PlacemarkEdit> edits,
    required final List<ApprovedGeometryFix> geometryFixes,
  });
}

class KmlRepositoryImpl implements KmlRepository {
  KmlRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<KmlAnalysis> analyzeKmlFile(
    final File file, {
    required final double gapThresholdMeters,
    required final double overlapThresholdSquareMeters,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.uri.pathSegments.last,
        ),
        'gap_threshold_meters': gapThresholdMeters,
        'overlap_threshold_square_meters': overlapThresholdSquareMeters,
      });

      final response = await _dio.post<Map<String, dynamic>>(
        '/kml/analyze',
        data: formData,
      );

      return KmlAnalysis.fromJson(response.data!);
    } catch (error) {
      ErrorHandler.handleException(error);
    }
  }

  @override
  Future<GeometryFixPreview> previewGeometryFix({
    required final GeometryIssue issue,
    required final Map<int, List<LatLng>> coordinatesByIndex,
    required final double gapThresholdMeters,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/kml/geometry-fix-preview',
        data: {
          'issue': {
            'kind': issue.kind,
            'placemark_indices': issue.placemarkIndices,
            'severity': issue.severity,
            'distance_meters': issue.distanceMeters,
            'area_square_meters': issue.areaSquareMeters,
          },
          'coordinates_by_index': coordinatesByIndex.map(
            (final index, final ring) => MapEntry(
              '$index',
              [ring.map((final p) => [p.longitude, p.latitude]).toList()],
            ),
          ),
          'gap_threshold_meters': gapThresholdMeters,
        },
      );

      return GeometryFixPreview.fromJson(response.data!);
    } catch (error) {
      ErrorHandler.handleException(error);
    }
  }

  @override
  Future<KmlExportResult> exportKml({
    required final File originalFile,
    required final List<PlacemarkEdit> edits,
    required final List<ApprovedGeometryFix> geometryFixes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          originalFile.path,
          filename: originalFile.uri.pathSegments.last,
        ),
        'edits_json': jsonEncode(
          edits
              .where((final e) => !e.isEmpty)
              .map(
                (final e) => {
                  'placemark_index': e.placemarkIndex,
                  if (e.title != null) 'title': e.title,
                  if (e.descriptionFieldOverrides != null)
                    'description_field_overrides': e.descriptionFieldOverrides,
                },
              )
              .toList(),
        ),
        'geometry_fixes_json': jsonEncode(
          geometryFixes
              .map(
                (final f) => {
                  'placemark_index': f.placemarkIndex,
                  'coordinates': [
                    f.newOuterRing
                        .map((final p) => [p.longitude, p.latitude])
                        .toList(),
                  ],
                },
              )
              .toList(),
        ),
      });

      final response = await _dio.post<Map<String, dynamic>>(
        '/kml/export',
        data: formData,
      );

      return KmlExportResult.fromJson(response.data!);
    } catch (error) {
      ErrorHandler.handleException(error);
    }
  }
}
