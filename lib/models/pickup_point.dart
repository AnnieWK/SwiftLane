class PickupPoint {
  final String id;
  final String name;
  final String city; // "Accra" or "Kumasi"
  final double latitude;
  final double longitude;

  const PickupPoint({
    required this.id,
    required this.name,
    required this.city,
    required this.latitude,
    required this.longitude,
  });
}
