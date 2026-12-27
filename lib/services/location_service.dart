import 'package:geolocator/geolocator.dart';

import '../data/dummy_data.dart';

class LocationResult {
  final LocationWeather? nearest; // null when the position is unknown
  final bool outsideBandung;
  final String? error;

  const LocationResult({this.nearest, this.outsideBandung = false, this.error});
}

/// Simple rectangle around Kota Bandung. It is an approximation, so places
/// just across the city border (for example in Cimahi) may count as inside.
bool isInsideBandung(double latitude, double longitude) {
  return latitude >= -6.97 &&
      latitude <= -6.84 &&
      longitude >= 107.54 &&
      longitude <= 107.74;
}

LocationWeather findNearest(double latitude, double longitude) {
  double distanceTo(LocationWeather place) => Geolocator.distanceBetween(
      latitude, longitude, place.latitude, place.longitude);

  return allLocations
      .reduce((a, b) => distanceTo(a) <= distanceTo(b) ? a : b);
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
      outsideBandung:
          !isInsideBandung(position.latitude, position.longitude),
    );
  } catch (e) {
    return const LocationResult(error: 'Lokasi tidak dapat ditemukan.');
  }
}
