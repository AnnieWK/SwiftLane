import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as osm;

import '../../core/config/map_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/pickup_points.dart';
import '../../models/pickup_point.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/customer_bottom_navigation.dart';
import '../../widgets/notification_action.dart';
import '../profile/profile_screen.dart';
import '../ride/ride_history_screen.dart';
import '../ride/select_destination_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PickupPoint? _tappedPoint;

  Set<Marker> get _pickupMarkers => kSwiftLanePickupPoints.map((point) {
        final selected = _tappedPoint?.id == point.id;
        return Marker(
          markerId: MarkerId(point.id),
          position: LatLng(point.latitude, point.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            selected ? BitmapDescriptor.hueAzure : BitmapDescriptor.hueOrange,
          ),
          infoWindow: InfoWindow(title: point.name, snippet: point.city),
          onTap: () => setState(() => _tappedPoint = point),
        );
      }).toSet();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('SwiftLane'),
        actions: const [NotificationAction()],
      ),
      drawer: const SwiftLaneDrawer(),
      bottomNavigationBar: CustomerBottomNavigation(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const RideHistoryScreen()),
              (route) => false,
            );
          } else if (index == 2) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
              (route) => false,
            );
          }
        },
      ),
      body: Stack(
        children: [
          if (useGoogleMaps)
            GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(kMapDefaultLat, kMapDefaultLng),
                zoom: kMapDefaultZoom,
              ),
              markers: _pickupMarkers,
              myLocationButtonEnabled: true,
              compassEnabled: true,
              mapToolbarEnabled: false,
            )
          else
            osm.FlutterMap(
              options: const osm.MapOptions(
                initialCenter: osm.LatLng(kMapDefaultLat, kMapDefaultLng),
                initialZoom: kMapDefaultZoom,
                minZoom: 6,
                maxZoom: 17,
              ),
              children: [
                osm.TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.swiftlane.swiftlane',
                ),
                osm.MarkerLayer(
                  markers: kSwiftLanePickupPoints
                      .map(
                        (point) => osm.Marker(
                          point: osm.LatLng(point.latitude, point.longitude),
                          width: 42,
                          height: 42,
                          child: GestureDetector(
                            onTap: () => setState(() => _tappedPoint = point),
                            child: Icon(
                              Icons.location_on_rounded,
                              color: _tappedPoint?.id == point.id
                                  ? AppColors.navy
                                  : AppColors.orange,
                              size: 38,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          if (_tappedPoint != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 106,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(14),
                color: AppColors.navy,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          color: AppColors.orange, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tappedPoint!.name,
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${_tappedPoint!.city} · SwiftLane point',
                              style: const TextStyle(
                                color: AppColors.greyLight,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.greyLight, size: 18),
                        onPressed: () => setState(() => _tappedPoint = null),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(18),
              color: AppColors.white,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SelectDestinationScreen(),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Icon(Icons.local_shipping_rounded,
                          color: AppColors.navy),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Book and track a delivery',
                                style: Theme.of(context).textTheme.titleLarge),
                            const Text(
                              'Choose pickup and destination directly on the map',
                              style: TextStyle(
                                  color: AppColors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16, color: AppColors.orange),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
