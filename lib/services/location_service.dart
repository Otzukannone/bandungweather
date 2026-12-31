import 'package:geolocator/geolocator.dart';

import '../data/bandung_border.dart';
import '../data/locations.dart';

class LocationResult {
  final District? nearest; // null when the position is unknown
  final bool outsideBandung;
  final String? error;

  final double? latitude, longitude; // the real GPS position

  const LocationResult({
    this.nearest,
    this.outsideBandung = false,
    this.error,
    this.latitude,
    this.longitude,
  });
}

/// True when the point is inside the Kota Bandung border.
bool isInsideBandung(double latitude, double longitude) {
  // Count how many border edges lie to the east: odd means inside.
  var inside = false;
  var previous = kotaBandungBorder.last;
  for (final point in kotaBandungBorder) {
    if ((point.latitude > latitude) != (previous.latitude > latitude)) {
      final crossing =
          point.longitude +
          (latitude - point.latitude) /
              (previous.latitude - point.latitude) *
              (previous.longitude - point.longitude);
      if (longitude < crossing) inside = !inside;
    }
    previous = point;
  }
  return inside;
}

District findNearest(double latitude, double longitude) {
  double distanceTo(District place) => Geolocator.distanceBetween(
    latitude,
    longitude,
    place.latitude,
    place.longitude,
  );

  return allLocations.reduce((a, b) => distanceTo(a) <= distanceTo(b) ? a : b);
}

Future<LocationResult> detectLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult(error: 'GPS belum aktif.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return const LocationResult(error: 'Izin lokasi tidak diberikan.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );

    return LocationResult(
      nearest: findNearest(position.latitude, position.longitude),
      outsideBandung: !isInsideBandung(position.latitude, position.longitude),
      latitude: position.latitude,
      longitude: position.longitude,
    );
  } catch (e) {
    return const LocationResult(error: 'Lokasi tidak dapat ditemukan.');
  }
}
