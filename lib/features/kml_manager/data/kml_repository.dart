import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/errors/error_handler.dart';
import 'models/kml_analysis.dart';

abstract class KmlRepository {
  Future<KmlAnalysis> analyzeKmlFile(
    final File file, {
    required final double gapThresholdMeters,
    required final double overlapThresholdSquareMeters,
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
}
