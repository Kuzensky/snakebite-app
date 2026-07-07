import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Requests permission and returns the device's current position
  /// using GPS only — works with zero connectivity.
  static Future<Position?> getCurrentLocation() async {
    final permission = await _ensurePermission();
    if (!permission) return null;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
    } catch (_) {
      // Fall back to last known position if a fresh GPS fix times out
      // (common indoors) — better than nothing in an emergency.
      return await Geolocator.getLastKnownPosition();
    }
  }

  static Future<Stream<Position>?> watchCurrentLocation() async {
    final permission = await _ensurePermission();
    if (!permission) return null;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    );
    return Geolocator.getPositionStream(locationSettings: settings);
  }

  static Future<bool> _ensurePermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
