import 'dart:convert';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class KmlExportResult extends Equatable {
  final String fileName;
  final Uint8List kmlBytes;
  final int changedPlacemarkCount;

  const KmlExportResult({
    required this.fileName,
    required this.kmlBytes,
    required this.changedPlacemarkCount,
  });

  factory KmlExportResult.fromJson(final Map<String, dynamic> json) {
    return KmlExportResult(
      fileName: json['file_name'] as String,
      kmlBytes: base64Decode(json['kml_base64'] as String),
      changedPlacemarkCount: json['changed_placemark_count'] as int,
    );
  }

  @override
  List<Object?> get props => [fileName, kmlBytes, changedPlacemarkCount];
}
