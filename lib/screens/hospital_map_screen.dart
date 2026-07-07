import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/hospitals.dart';
import '../models/hospital.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';

/// Uses pre-downloaded MBTiles/OSM tiles bundled with the app for the pilot
/// province in production. The current tile layer is for local development.
class HospitalMapScreen extends StatefulWidget {
  final bool autoRouteNearest;
  final LatLng? initialUserLocation;

  const HospitalMapScreen({
    super.key,
    this.autoRouteNearest = false,
    this.initialUserLocation,
  });

  @override
  State<HospitalMapScreen> createState() => _HospitalMapScreenState();
}

class _HospitalMapScreenState extends State<HospitalMapScreen> {
  final MapController _mapController = MapController();
  Hospital? _selectedHospital;
  LatLng? _userLocation;
  StreamSubscription<Position>? _positionSubscription;
  bool _isLocating = true;
  bool _autoRouteCompleted = false;
  bool _followRoute = false;

  List<Hospital> get _sortedHospitals {
    final hospitals = [...pilotHospitals];
    hospitals.sort((a, b) {
      if (a.hasAntivenom != b.hasAntivenom) {
        return a.hasAntivenom ? -1 : 1;
      }
      final userLocation = _userLocation;
      if (userLocation == null) return 0;
      return _distanceMeters(a).compareTo(_distanceMeters(b));
    });
    return hospitals;
  }

  @override
  void initState() {
    super.initState();
    _userLocation = widget.initialUserLocation;
    if (_userLocation != null) {
      _isLocating = false;
      _tryAutoRoute(focusAfterFrame: true);
    }
    _loadUserLocation();
    _startLiveLocationUpdates();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadUserLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (!mounted) return;

    setState(() {
      _isLocating = false;
      if (position != null) {
        _userLocation = LatLng(position.latitude, position.longitude);
      }
    });
    _tryAutoRoute(focusAfterFrame: true);
  }

  Future<void> _startLiveLocationUpdates() async {
    final stream = await LocationService.watchCurrentLocation();
    if (!mounted || stream == null) return;

    _positionSubscription = stream.listen((position) {
      if (!mounted) return;
      setState(() {
        _isLocating = false;
        _userLocation = LatLng(position.latitude, position.longitude);
      });
      _tryAutoRoute();
      if (_followRoute && _selectedHospital != null) {
        _focusRoute(_selectedHospital!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedHospital = _selectedHospital;
    final center = _userLocation ??
        LatLng(
          pilotHospitals.first.latitude,
          pilotHospitals.first.longitude,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Nearest Hospitals')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: center, initialZoom: 11),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.snakebite_sos',
              ),
              if (_routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePoints,
                      color: Colors.blue,
                      strokeWidth: 6,
                    ),
                    Polyline(
                      points: _routePoints,
                      color: Colors.white.withValues(alpha: 0.90),
                      strokeWidth: 2,
                    ),
                  ],
                ),
              MarkerLayer(markers: _buildMarkers()),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: _MapStatusCard(
              isLocating: _isLocating,
              selectedHospital: selectedHospital,
              antivenomCount:
                  pilotHospitals.where((h) => h.hasAntivenom).length,
              distanceText: selectedHospital == null
                  ? null
                  : _formatDistance(_distanceMeters(selectedHospital)),
            ),
          ),
          if (selectedHospital == null)
            DraggableScrollableSheet(
              initialChildSize: 0.27,
              minChildSize: 0.18,
              maxChildSize: 0.58,
              builder: (context, controller) {
                return _HospitalListSheet(
                  controller: controller,
                  hospitals: _sortedHospitals,
                  distanceFor: (hospital) =>
                      _formatDistance(_distanceMeters(hospital)),
                  onTap: _selectHospital,
                );
              },
            )
          else
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _DirectionsCard(
                hospital: selectedHospital,
                distance: _formatDistance(_distanceMeters(selectedHospital)),
                hasUserLocation: _userLocation != null,
                onClose: () => setState(() => _selectedHospital = null),
                onRecenter: () => _focusRoute(selectedHospital),
              ),
            ),
        ],
      ),
    );
  }

  List<LatLng> get _routePoints {
    final userLocation = _userLocation;
    final hospital = _selectedHospital;
    if (userLocation == null || hospital == null) return const [];
    return [
      userLocation,
      LatLng(hospital.latitude, hospital.longitude),
    ];
  }

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];
    final userLocation = _userLocation;

    if (userLocation != null) {
      markers.add(
        Marker(
          point: userLocation,
          width: 54,
          height: 54,
          child: const _UserMarker(),
        ),
      );
    }

    markers.addAll(
      pilotHospitals.map((hospital) {
        final isSelected = identical(hospital, _selectedHospital);
        return Marker(
          point: LatLng(hospital.latitude, hospital.longitude),
          width: isSelected ? 66 : 52,
          height: isSelected ? 66 : 52,
          child: GestureDetector(
            onTap: () => _selectHospital(hospital),
            child: _HospitalMarker(
              hospital: hospital,
              isSelected: isSelected,
            ),
          ),
        );
      }),
    );

    return markers;
  }

  void _selectHospital(Hospital hospital) {
    setState(() {
      _selectedHospital = hospital;
      _followRoute = false;
    });
    _focusRoute(hospital);
  }

  void _tryAutoRoute({bool focusAfterFrame = false}) {
    if (!widget.autoRouteNearest ||
        _autoRouteCompleted ||
        _userLocation == null ||
        pilotHospitals.isEmpty) {
      return;
    }

    final nearest = _nearestAntivenomHospital();
    setState(() {
      _selectedHospital = nearest;
      _autoRouteCompleted = true;
      _followRoute = true;
    });

    if (focusAfterFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusRoute(nearest);
      });
    } else {
      _focusRoute(nearest);
    }
  }

  Hospital _nearestAntivenomHospital() {
    final antivenomHospitals =
        pilotHospitals.where((hospital) => hospital.hasAntivenom).toList();
    final candidates =
        antivenomHospitals.isEmpty ? [...pilotHospitals] : antivenomHospitals;
    candidates.sort((a, b) => _distanceMeters(a).compareTo(_distanceMeters(b)));
    return candidates.first;
  }

  void _focusRoute(Hospital hospital) {
    final userLocation = _userLocation;
    final destination = LatLng(hospital.latitude, hospital.longitude);

    if (userLocation == null) {
      _mapController.move(destination, 14);
      return;
    }

    final midpoint = LatLng(
      (userLocation.latitude + destination.latitude) / 2,
      (userLocation.longitude + destination.longitude) / 2,
    );
    final distance = _distanceMeters(hospital);
    final zoom = distance > 25000
        ? 9.0
        : distance > 12000
            ? 10.0
            : distance > 5000
                ? 11.0
                : 13.0;
    _mapController.move(midpoint, zoom);
  }

  double _distanceMeters(Hospital hospital) {
    final userLocation = _userLocation;
    if (userLocation == null) return 0;
    return Geolocator.distanceBetween(
      userLocation.latitude,
      userLocation.longitude,
      hospital.latitude,
      hospital.longitude,
    );
  }

  String _formatDistance(double meters) {
    if (_userLocation == null) return 'GPS pending';
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}

class _MapStatusCard extends StatelessWidget {
  final bool isLocating;
  final Hospital? selectedHospital;
  final int antivenomCount;
  final String? distanceText;

  const _MapStatusCard({
    required this.isLocating,
    required this.selectedHospital,
    required this.antivenomCount,
    required this.distanceText,
  });

  @override
  Widget build(BuildContext context) {
    final hospital = selectedHospital;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              hospital == null ? Icons.inventory_2_outlined : Icons.alt_route,
              color: hospital == null ? AppColors.warning : AppColors.care,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hospital == null
                    ? isLocating
                        ? 'Getting your location for nearest antivenom sites'
                        : '$antivenomCount antivenom-ready sites in pilot data'
                    : '${hospital.name} - ${distanceText ?? ''}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HospitalListSheet extends StatelessWidget {
  final ScrollController controller;
  final List<Hospital> hospitals;
  final String Function(Hospital hospital) distanceFor;
  final ValueChanged<Hospital> onTap;

  const _HospitalListSheet({
    required this.controller,
    required this.hospitals,
    required this.distanceFor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Antivenom Hospitals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          for (final hospital in hospitals) ...[
            _HospitalListTile(
              hospital: hospital,
              distance: distanceFor(hospital),
              onTap: () => onTap(hospital),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _DirectionsCard extends StatelessWidget {
  final Hospital hospital;
  final String distance;
  final bool hasUserLocation;
  final VoidCallback onClose;
  final VoidCallback onRecenter;

  const _DirectionsCard({
    required this.hospital,
    required this.distance,
    required this.hasUserLocation,
    required this.onClose,
    required this.onRecenter,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: hospital.hasAntivenom
                      ? AppColors.care.withValues(alpha: 0.12)
                      : AppColors.warning.withValues(alpha: 0.14),
                  foregroundColor: hospital.hasAntivenom
                      ? AppColors.care
                      : AppColors.warning,
                  child: const Icon(Icons.local_hospital),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hospital.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        hospital.hasAntivenom
                            ? 'Antivenom confirmed in stock'
                            : 'Antivenom stock not confirmed',
                        style: TextStyle(
                          color: hospital.hasAntivenom
                              ? AppColors.care
                              : AppColors.warning,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close directions',
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _RouteMetric(
                  icon: Icons.route,
                  label: 'Direct distance',
                  value: distance,
                ),
                const SizedBox(width: 10),
                _RouteMetric(
                  icon: Icons.phone_outlined,
                  label: 'Contact',
                  value: hospital.contactNumber,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onRecenter,
                    icon: const Icon(Icons.near_me),
                    label: Text(hasUserLocation ? 'Center Route' : 'Show Site'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Route preview is a direct GPS line. Add an offline routing engine later for road-by-road navigation.',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _RouteMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.ink, size: 20),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HospitalListTile extends StatelessWidget {
  final Hospital hospital;
  final String distance;
  final VoidCallback onTap;

  const _HospitalListTile({
    required this.hospital,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: hospital.hasAntivenom
              ? AppColors.care.withValues(alpha: 0.12)
              : AppColors.warning.withValues(alpha: 0.14),
          foregroundColor:
              hospital.hasAntivenom ? AppColors.care : AppColors.warning,
          child: const Icon(Icons.local_hospital),
        ),
        title: Text(
          hospital.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          hospital.hasAntivenom
              ? 'Antivenom ready - $distance'
              : 'Stock unconfirmed - $distance',
        ),
        trailing: const Icon(Icons.directions),
      ),
    );
  }
}

class _HospitalMarker extends StatelessWidget {
  final Hospital hospital;
  final bool isSelected;

  const _HospitalMarker({
    required this.hospital,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = hospital.hasAntivenom ? AppColors.care : AppColors.muted;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppColors.emergency : color,
        border: Border.all(color: Colors.white, width: isSelected ? 4 : 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        isSelected ? Icons.navigation : Icons.local_hospital,
        color: Colors.white,
        size: isSelected ? 34 : 28,
      ),
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.blue,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(Icons.my_location, color: Colors.white, size: 28),
    );
  }
}
