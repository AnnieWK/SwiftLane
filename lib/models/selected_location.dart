import 'pickup_point.dart';

class SelectedLocation {
  final String label;
  final double latitude;
  final double longitude;
  final PickupPoint? fixedPoint;

  const SelectedLocation({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.fixedPoint,
  });

  factory SelectedLocation.fromFixedPoint(PickupPoint point) {
    return SelectedLocation(
      label: point.name,
      latitude: point.latitude,
      longitude: point.longitude,
      fixedPoint: point,
    );
  }

  bool get isFixedPoint => fixedPoint != null;
}
