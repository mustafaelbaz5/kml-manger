import 'package:equatable/equatable.dart';

class BoundingBox extends Equatable {
  final double minLon;
  final double minLat;
  final double maxLon;
  final double maxLat;

  const BoundingBox({
    required this.minLon,
    required this.minLat,
    required this.maxLon,
    required this.maxLat,
  });

  factory BoundingBox.fromJson(final Map<String, dynamic> json) {
    return BoundingBox(
      minLon: (json['min_lon'] as num).toDouble(),
      minLat: (json['min_lat'] as num).toDouble(),
      maxLon: (json['max_lon'] as num).toDouble(),
      maxLat: (json['max_lat'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [minLon, minLat, maxLon, maxLat];
}

class GeometryMetrics extends Equatable {
  final int pointCount;
  final double areaSquareMeters;
  final bool isValid;
  final BoundingBox boundingBox;

  const GeometryMetrics({
    required this.pointCount,
    required this.areaSquareMeters,
    required this.isValid,
    required this.boundingBox,
  });

  factory GeometryMetrics.fromJson(final Map<String, dynamic> json) {
    return GeometryMetrics(
      pointCount: json['point_count'] as int,
      areaSquareMeters: (json['area_square_meters'] as num).toDouble(),
      isValid: json['is_valid'] as bool? ?? false,
      boundingBox: BoundingBox.fromJson(
        json['bounding_box'] as Map<String, dynamic>,
      ),
    );
  }

  double get areaFeddan => areaSquareMeters / 4200.83;

  @override
  List<Object?> get props => [pointCount, areaSquareMeters, isValid, boundingBox];
}
