import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' as osm;

import '../../core/config/map_config.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/pickup_points.dart';
import '../../models/pickup_point.dart';
import '../../models/selected_location.dart';
import '../../widgets/primary_button.dart';

class LocationPickerScreen extends StatefulWidget {
  final String title;
  final bool allowCurrentLocation;
  final SelectedLocation? initialLocation;

  const LocationPickerScreen({
    super.key,
    required this.title,
    required this.allowCurrentLocation,
    this.initialLocation,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  static const _googleGeocodingApiKey =
      String.fromEnvironment('GOOGLE_MAPS_API_KEY');
  final _landmarkController = TextEditingController();
  final osm.MapController _osmMapController = osm.MapController();
  GoogleMapController? _mapController;
  SelectedLocation? _selection;
  bool _locating = false;
  bool _searching = false;
  bool _showCurrentLocation = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _selection = widget.initialLocation;
  }

  @override
  void dispose() {
    _landmarkController.dispose();
    _osmMapController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _moveCamera(double latitude, double longitude,
      {double zoom = 14}) async {
    if (useGoogleMaps) {
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(latitude, longitude), zoom),
      );
    } else {
      _osmMapController.move(osm.LatLng(latitude, longitude), zoom);
    }
  }

  void _selectFixedPoint(PickupPoint point, {String? message}) {
    setState(() {
      _selection = SelectedLocation.fromFixedPoint(point);
      _message = message;
    });
    _moveCamera(point.latitude, point.longitude);
  }

  void _selectMapPoint(LatLng point) {
    setState(() {
      _message = 'Custom locations add GHS 15 to this endpoint.';
      _selection = SelectedLocation(
        label: 'Pinned location (${point.latitude.toStringAsFixed(5)}, '
            '${point.longitude.toStringAsFixed(5)})',
        latitude: point.latitude,
        longitude: point.longitude,
      );
    });
  }

  Future<void> _searchLandmark() async {
    final query = _landmarkController.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _searching = true;
      _message = null;
    });
    try {
      final (latitude, longitude) = await _geocodeLandmark(query);
      PickupPoint? nearest;
      var nearestMeters = double.infinity;
      for (final point in kSwiftLanePickupPoints) {
        final meters = Geolocator.distanceBetween(
          latitude,
          longitude,
          point.latitude,
          point.longitude,
        );
        if (meters < nearestMeters) {
          nearestMeters = meters;
          nearest = point;
        }
      }
      if (!mounted || nearest == null) return;
      _selectFixedPoint(
        nearest,
        message: '${nearest.name} is the closest SwiftLane point to "$query" '
            '(${(nearestMeters / 1000).toStringAsFixed(1)} km away).',
      );
    } on _LocationException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = 'Landmark not found. Try a more specific Ghana location.';
        });
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<(double, double)> _geocodeLandmark(String query) async {
    if (!kIsWeb) {
      final matches = await locationFromAddress('$query, Ghana');
      if (matches.isEmpty) {
        throw const _LocationException('Landmark not found.');
      }
      return (matches.first.latitude, matches.first.longitude);
    }

    if (_googleGeocodingApiKey.isEmpty) {
      throw const _LocationException(
        'Web landmark search needs GOOGLE_MAPS_API_KEY. See '
        'GOOGLE_MAPS_SETUP.md.',
      );
    }
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      {'address': '$query, Ghana', 'key': _googleGeocodingApiKey},
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw const _LocationException('Google landmark search is unavailable.');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List<dynamic>? ?? const [];
    if (results.isEmpty) {
      throw const _LocationException('Landmark not found.');
    }
    final geometry = (results.first as Map<String, dynamic>)['geometry']
        as Map<String, dynamic>;
    final location = geometry['location'] as Map<String, dynamic>;
    return (
      (location['lat'] as num).toDouble(),
      (location['lng'] as num).toDouble(),
    );
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locating = true;
      _message = null;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const _LocationException('Turn on location services first.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const _LocationException(
          'Location permission is required to use your current position.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;
      setState(() {
        _showCurrentLocation = true;
        _selection = SelectedLocation(
          label: 'Current location',
          latitude: position.latitude,
          longitude: position.longitude,
        );
        _message = 'Current-location pickup adds GHS 15 unless it matches a '
            'SwiftLane point.';
      });
      _moveCamera(position.latitude, position.longitude, zoom: 15);
    } on _LocationException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Could not read your location. Try again.');
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Set<Marker> get _markers {
    final markers = kSwiftLanePickupPoints.map((point) {
      final selected = _selection?.fixedPoint?.id == point.id;
      return Marker(
        markerId: MarkerId(point.id),
        position: LatLng(point.latitude, point.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          selected ? BitmapDescriptor.hueAzure : BitmapDescriptor.hueOrange,
        ),
        infoWindow: InfoWindow(title: point.name, snippet: point.city),
        onTap: () => _selectFixedPoint(point),
      );
    }).toSet();
    if (_selection != null && !_selection!.isFixedPoint) {
      markers.add(
        Marker(
          markerId: const MarkerId('custom-selection'),
          position: LatLng(_selection!.latitude, _selection!.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
          infoWindow: InfoWindow(title: _selection!.label),
        ),
      );
    }
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final initial = _selection == null
        ? const LatLng(kMapDefaultLat, kMapDefaultLng)
        : LatLng(_selection!.latitude, _selection!.longitude);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        children: [
          if (useGoogleMaps)
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initial,
                zoom: _selection == null ? kMapDefaultZoom : 14,
              ),
              markers: _markers,
              onTap: _selectMapPoint,
              onMapCreated: (controller) => _mapController = controller,
              myLocationEnabled: _showCurrentLocation,
              myLocationButtonEnabled: _showCurrentLocation,
              mapToolbarEnabled: false,
            )
          else
            osm.FlutterMap(
              mapController: _osmMapController,
              options: osm.MapOptions(
                initialCenter: osm.LatLng(initial.latitude, initial.longitude),
                initialZoom: _selection == null ? kMapDefaultZoom : 14,
                minZoom: 6,
                maxZoom: 18,
                onTap: (_, point) =>
                    _selectMapPoint(LatLng(point.latitude, point.longitude)),
              ),
              children: [
                osm.TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.swiftlane.swiftlane',
                ),
                osm.MarkerLayer(
                  markers: [
                    ...kSwiftLanePickupPoints.map(
                      (point) => osm.Marker(
                        point: osm.LatLng(point.latitude, point.longitude),
                        width: 42,
                        height: 42,
                        child: GestureDetector(
                          onTap: () => _selectFixedPoint(point),
                          child: Icon(
                            Icons.location_on_rounded,
                            color: _selection?.fixedPoint?.id == point.id
                                ? AppColors.navy
                                : AppColors.orange,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                    if (_selection != null && !_selection!.isFixedPoint)
                      osm.Marker(
                        point: osm.LatLng(
                          _selection!.latitude,
                          _selection!.longitude,
                        ),
                        width: 42,
                        height: 42,
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.error,
                          size: 40,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(14),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Select a listed pin, search a landmark, or tap the map for '
                  'a custom location.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.navy),
                ),
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.44,
            minChildSize: 0.3,
            maxChildSize: 0.78,
            builder: (context, scrollController) {
              return Material(
                elevation: 10,
                color: AppColors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(22)),
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.greyLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _landmarkController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _searchLandmark(),
                      decoration: InputDecoration(
                        labelText: 'Search a landmark',
                        hintText: 'e.g. Accra Mall or KNUST',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          onPressed: _searching ? null : _searchLandmark,
                          icon: _searching
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.near_me_rounded),
                        ),
                      ),
                    ),
                    if (widget.allowCurrentLocation) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _locating ? null : _useCurrentLocation,
                        icon: const Icon(Icons.my_location_rounded),
                        label: Text(
                          _locating
                              ? 'Finding your location…'
                              : 'Use my location',
                        ),
                      ),
                    ],
                    if (_message != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _message!,
                        style: const TextStyle(
                          color: AppColors.orangeDark,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      _selection?.label ?? 'No location selected',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    PrimaryButton(
                      label: 'Use this location',
                      onPressed: _selection == null
                          ? null
                          : () => Navigator.of(context).pop(_selection),
                    ),
                    const SizedBox(height: 18),
                    Text('Pinned SwiftLane locations',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    ...kSwiftLanePickupPoints.map(
                      (point) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.location_on_rounded,
                            color: AppColors.orange),
                        title: Text(point.name),
                        subtitle: Text('${point.city} · no extra fee'),
                        trailing: _selection?.fixedPoint?.id == point.id
                            ? const Icon(Icons.check_circle_rounded,
                                color: AppColors.success)
                            : null,
                        onTap: () => _selectFixedPoint(point),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LocationException implements Exception {
  final String message;
  const _LocationException(this.message);
}
