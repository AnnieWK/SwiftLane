import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart' as osm;
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/pickup_points.dart';
import '../../models/delivery_job.dart';
import '../../models/ride_request.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/notification_action.dart';
import '../navigation/driver_navigation_screen.dart';

class CourierHomeScreen extends StatefulWidget {
  const CourierHomeScreen({super.key});

  @override
  State<CourierHomeScreen> createState() => _CourierHomeScreenState();
}

class _CourierHomeScreenState extends State<CourierHomeScreen> {
  bool _isOnline = true;
  String? _busyJobId;

  Future<void> _submitProof(DeliveryJob job) async {
    setState(() => _busyJobId = job.request.id);
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 78,
        maxWidth: 1600,
      );
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      context.read<AppState>().submitRiderProof(job.request.id, bytes);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo submitted. Waiting for the customer photo.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busyJobId = null);
    }
  }

  void _performAction(DeliveryJob job) {
    final state = context.read<AppState>();
    if (job.status == DeliveryStatus.available) {
      if (!_isOnline) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Go online before accepting a job.')),
        );
        return;
      }
      state.acceptDelivery(job.request.id);
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => DriverNavigationScreen(deliveryId: job.request.id),
      ));
    } else if (job.status == DeliveryStatus.accepted ||
        job.status == DeliveryStatus.pickedUp) {
      state.advanceDelivery(job.request.id);
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => DriverNavigationScreen(deliveryId: job.request.id),
      ));
    } else if (job.status == DeliveryStatus.inTransit) {
      _submitProof(job);
    }
  }

  String? _actionLabel(DeliveryStatus status) => switch (status) {
        DeliveryStatus.available => 'Accept delivery',
        DeliveryStatus.accepted => 'Mark parcel picked up',
        DeliveryStatus.pickedUp => 'Start delivery',
        DeliveryStatus.inTransit => 'Submit delivery photo',
        DeliveryStatus.awaitingCustomerProof => null,
        DeliveryStatus.delivered => null,
      };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final jobs = state.riderJobs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Courier dashboard'),
        actions: const [NotificationAction()],
      ),
      drawer: const SwiftLaneDrawer(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Hello, ${user?.fullName.isNotEmpty == true ? user!.fullName : 'courier'}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              user?.isBicycleOnlyRider == true
                  ? 'Bicycle assignments are enabled for your account.'
                  : 'Bicycle and motorized assignments are enabled.',
            ),
            if (user?.isRider == true) ...[
              const SizedBox(height: 6),
              Text(
                'Earnings share: ${(user!.earningsShare * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: AppColors.orangeDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 20),
            _OnlineCard(
              isOnline: _isOnline,
              onChanged: (value) => setState(() => _isOnline = value),
            ),
            const SizedBox(height: 16),
            const _CourierServiceMap(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Assignments',
                    style: Theme.of(context).textTheme.titleLarge),
                Text('${jobs.length} jobs',
                    style: const TextStyle(color: AppColors.grey)),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Available jobs and new customer bookings appear here automatically.',
              style: TextStyle(color: AppColors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),
            if (jobs.isEmpty)
              const _EmptyJobs()
            else
              ...jobs.map(
                (job) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _JobCard(
                    job: job,
                    actionLabel: _actionLabel(job.status),
                    loading: _busyJobId == job.request.id,
                    onAction: () => _performAction(job),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CourierServiceMap extends StatelessWidget {
  const _CourierServiceMap();

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 220,
          child: Stack(
            children: [
              osm.FlutterMap(
                options: const osm.MapOptions(
                  initialCenter: osm.LatLng(kMapDefaultLat, kMapDefaultLng),
                  initialZoom: kMapDefaultZoom,
                  minZoom: 6,
                  maxZoom: 17,
                ),
                children: [
                  osm.TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.swiftlane.swiftlane',
                  ),
                  osm.MarkerLayer(
                    markers: kSwiftLanePickupPoints
                        .map((point) => osm.Marker(
                              point: osm.LatLng(
                                point.latitude,
                                point.longitude,
                              ),
                              width: 38,
                              height: 38,
                              child: Tooltip(
                                message: point.name,
                                child: const Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.orange,
                                  size: 34,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const osm.RichAttributionWidget(
                    attributions: [
                      osm.TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              Positioned(
                left: 10,
                top: 10,
                child: Material(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    child: Text(
                      'SwiftLane service map',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _OnlineCard extends StatelessWidget {
  final bool isOnline;
  final ValueChanged<bool> onChanged;
  const _OnlineCard({required this.isOnline, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(isOnline ? Icons.location_searching : Icons.location_disabled,
              color: AppColors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isOnline ? 'Online and ready for work' : 'You are offline',
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Switch(
            value: isOnline,
            activeTrackColor: AppColors.orange,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final DeliveryJob job;
  final String? actionLabel;
  final bool loading;
  final VoidCallback onAction;
  const _JobCard({
    required this.job,
    required this.actionLabel,
    required this.loading,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final ride = job.request;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.greyLight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${ride.pickupLabel} → ${ride.destinationLabel}',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${ride.courierType.label} • ${ride.distanceKm.toStringAsFixed(1)} km • GH₵ ${ride.totalFare.toStringAsFixed(2)}',
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(job.status.label,
              style: const TextStyle(
                color: AppColors.orangeDark,
                fontWeight: FontWeight.w600,
              )),
          if (job.riderProof != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(job.riderProof!, height: 100, width: 140,
                  fit: BoxFit.cover),
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: loading ? null : onAction,
                child: Text(loading ? 'Opening camera…' : actionLabel!),
              ),
            ),
          ] else if (job.status == DeliveryStatus.awaitingCustomerProof) ...[
            const SizedBox(height: 10),
            const Text('Customer must now upload their confirmation photo.',
                style: TextStyle(color: AppColors.grey, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}

class _EmptyJobs extends StatelessWidget {
  const _EmptyJobs();
  @override
  Widget build(BuildContext context) => const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('No assignments are available.')),
        ),
      );
}
