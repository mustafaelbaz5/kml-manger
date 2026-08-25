import 'package:equatable/equatable.dart';

/// Structured description fields, matching the Python service's
/// `DescriptionFields` schema field-for-field.
class ParsedDescription extends Equatable {
  final String rawText;
  final bool hasDescription;
  final String? holdingNumber;
  final String? ownerName;
  final String? nationalId;
  final String? associationName;
  final String? basinName;
  final String? landNumber;
  final String? feddan;
  final String? qirat;
  final String? sahm;
  final String? area;
  final String? cropType;
  final String? reformType;
  final String? creditType;
  final String? notes;

  const ParsedDescription({
    required this.rawText,
    required this.hasDescription,
    this.holdingNumber,
    this.ownerName,
    this.nationalId,
    this.associationName,
    this.basinName,
    this.landNumber,
    this.feddan,
    this.qirat,
    this.sahm,
    this.area,
    this.cropType,
    this.reformType,
    this.creditType,
    this.notes,
  });

  factory ParsedDescription.fromJson(final Map<String, dynamic> json) {
    final fields = (json['fields'] as Map<String, dynamic>?) ?? const {};
    return ParsedDescription(
      rawText: json['raw_text'] as String? ?? '',
      hasDescription: json['has_description'] as bool? ?? false,
      holdingNumber: fields['holding_number'] as String?,
      ownerName: fields['owner_name'] as String?,
      nationalId: fields['national_id'] as String?,
      associationName: fields['association_name'] as String?,
      basinName: fields['basin_name'] as String?,
      landNumber: fields['land_number'] as String?,
      feddan: fields['feddan'] as String?,
      qirat: fields['qirat'] as String?,
      sahm: fields['sahm'] as String?,
      area: fields['area'] as String?,
      cropType: fields['crop_type'] as String?,
      reformType: fields['reform_type'] as String?,
      creditType: fields['credit_type'] as String?,
      notes: fields['notes'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        rawText,
        hasDescription,
        holdingNumber,
        ownerName,
        nationalId,
        associationName,
        basinName,
        landNumber,
        feddan,
        qirat,
        sahm,
        area,
        cropType,
        reformType,
        creditType,
        notes,
      ];
}
