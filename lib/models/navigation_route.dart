class NavigationPoint {
  final double latitude;
  final double longitude;
  const NavigationPoint(this.latitude, this.longitude);
}

class NavigationRoute {
  final List<NavigationPoint> points;
  final int distanceMeters;
  final int durationSeconds;
  final String? arrivalTime;

  const NavigationRoute({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    this.arrivalTime,
  });

  factory NavigationRoute.fromMap(Map<String, dynamic> map) {
    return NavigationRoute(
      points: (map['points'] as List)
          .map((point) => NavigationPoint(
                (point['lat'] as num).toDouble(),
                (point['lng'] as num).toDouble(),
              ))
          .toList(),
      distanceMeters: map['distanceMeters'] as int,
      durationSeconds: map['durationSeconds'] as int,
      arrivalTime: map['arrivalTime'] as String?,
    );
  }
}
