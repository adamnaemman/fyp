import 'package:geolocator/geolocator.dart';

/// One GPS fix from the phone.
class GeoFix {
  const GeoFix({required this.lat, required this.lng, required this.accuracyM});

  final double lat;
  final double lng;
  final double accuracyM;
}

/// Phone location provider.
abstract class LocationService {
  Future<GeoFix?> current();
}

/// Real fix via geolocator. Returns null when location is off, no fix within
/// the time limit, or the permission is missing (the caller already checked).
class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  @override
  Future<GeoFix?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final Position p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return GeoFix(lat: p.latitude, lng: p.longitude, accuracyM: p.accuracy);
    } catch (_) {
      return null;
    }
  }
}

/// Simulator / test fix (the KICT demo point used by the seed data).
class SimulatedLocationService implements LocationService {
  const SimulatedLocationService({this.fix = const GeoFix(lat: 3.25264, lng: 101.73728, accuracyM: 15)});

  final GeoFix fix;

  @override
  Future<GeoFix?> current() async => fix;
}
