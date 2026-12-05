import '../core/constants/pickup_points.dart';
import 'pickup_point.dart';

enum CourierType { bicycle, scooter, motorcycle, car, van, truck }

extension CourierTypeLabel on CourierType {
  String get label => switch (this) {
        CourierType.bicycle => 'Bicycle Courier',
        CourierType.scooter => 'Scooter Courier',
        CourierType.motorcycle => 'Motorcycle Courier',
        CourierType.car => 'Car Courier',
        CourierType.van => 'Delivery Van',
        CourierType.truck => 'Cargo Truck',
      };

  String get description => switch (this) {
        CourierType.bicycle =>
          'Best for small parcels and short routes within one city',
        CourierType.scooter => 'Faster delivery for routes up to 25 km',
        CourierType.motorcycle => 'Fast delivery for small and medium parcels',
        CourierType.car => 'Protected transport for medium parcels',
        CourierType.van => 'Large parcels and intercity deliveries',
        CourierType.truck => 'Bulk goods, furniture, and heavy cargo',
      };

  double get baseFare => switch (this) {
        CourierType.bicycle => 12,
        CourierType.scooter => 18,
        CourierType.motorcycle => 22,
        CourierType.car => 35,
        CourierType.van => 80,
        CourierType.truck => 160,
      };

  double get perKmRate => switch (this) {
        CourierType.bicycle => 1.2,
        CourierType.scooter => 1.6,
        CourierType.motorcycle => 1.9,
        CourierType.car => 2.5,
        CourierType.van => 3.2,
        CourierType.truck => 5,
      };
}

class RideRequest {
  final String id;
  final PickupPoint? pickupPoint;
  final String? customPickupAddress;
  final double? customPickupLat;
  final double? customPickupLng;

  final PickupPoint? destinationPoint;
  final String destinationAddress;
  final double destinationLat;
  final double destinationLng;

  final CourierType courierType;
  final double distanceKm;

  RideRequest({
    required this.id,
    this.pickupPoint,
    this.customPickupAddress,
    this.customPickupLat,
    this.customPickupLng,
    this.destinationPoint,
    required this.destinationAddress,
    required this.destinationLat,
    required this.destinationLng,
    required this.courierType,
    required this.distanceKm,
  });

  bool get isOffPointPickup => pickupPoint == null;
  bool get isOffPointDestination => destinationPoint == null;

  double get pickupSurcharge => isOffPointPickup ? kOffPointSurcharge : 0;
  double get destinationSurcharge =>
      isOffPointDestination ? kOffPointSurcharge : 0;
  double get surcharge => pickupSurcharge + destinationSurcharge;

  double get distanceFare => distanceKm * courierType.perKmRate;
  double get totalFare => courierType.baseFare + distanceFare + surcharge;

  String get pickupLabel =>
      pickupPoint?.name ?? (customPickupAddress ?? 'Custom pickup');
  String get destinationLabel => destinationPoint?.name ?? destinationAddress;

  double get pickupLat => pickupPoint?.latitude ?? customPickupLat ?? 0;
  double get pickupLng => pickupPoint?.longitude ?? customPickupLng ?? 0;
}
