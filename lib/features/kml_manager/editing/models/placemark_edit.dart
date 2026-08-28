import 'package:equatable/equatable.dart';

/// Pending overrides for a single placemark, applied only at export time.
/// Null fields mean "no change" — the original value is kept.
class PlacemarkEdit extends Equatable {
  final int placemarkIndex;
  final String? title;
  final Map<String, String?>? descriptionFieldOverrides;

  const PlacemarkEdit({
    required this.placemarkIndex,
    this.title,
    this.descriptionFieldOverrides,
  });

  PlacemarkEdit copyWith({
    final String? title,
    final Map<String, String?>? descriptionFieldOverrides,
  }) {
    return PlacemarkEdit(
      placemarkIndex: placemarkIndex,
      title: title ?? this.title,
      descriptionFieldOverrides:
          descriptionFieldOverrides ?? this.descriptionFieldOverrides,
    );
  }

  bool get isEmpty =>
      title == null &&
      (descriptionFieldOverrides == null || descriptionFieldOverrides!.isEmpty);

  @override
  List<Object?> get props => [placemarkIndex, title, descriptionFieldOverrides];
}
