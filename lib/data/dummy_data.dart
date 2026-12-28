import 'package:flutter/material.dart';

import '../models/notification_rule.dart';

// Sample data only. The weather values will come from the API later,
// and the notification list will move to SQLite.

class LocationWeather {
  final String name;
  final int temperature;
  final String condition;
  final IconData icon;
  final Color color;
  final double latitude; // approximate centre of the district
  final double longitude;

  const LocationWeather(this.name, this.temperature, this.condition, this.icon,
      this.color, this.latitude, this.longitude);
}

const List<LocationWeather> allLocations = [
  LocationWeather('Coblong', 30, 'Cerah', Icons.wb_sunny, Colors.amber,
      -6.885, 107.615),
  LocationWeather('Sukajadi', 26, 'Hujan Ringan', Icons.grain, Colors.blue,
      -6.888, 107.595),
  LocationWeather('Antapani', 27, 'Berawan', Icons.cloud, Colors.lightBlue,
      -6.916, 107.661),
  LocationWeather('Lengkong', 29, 'Cerah Berawan', Icons.wb_cloudy, Colors.lightBlue,
      -6.935, 107.625),
  LocationWeather('Cicendo', 28, 'Berawan', Icons.cloud, Colors.lightBlue,
      -6.905, 107.59),
  LocationWeather('Buahbatu', 27, 'Hujan Ringan', Icons.grain, Colors.blue,
      -6.95, 107.656),
  LocationWeather('Cidadap', 25, 'Berawan', Icons.cloud, Colors.lightBlue,
      -6.865, 107.605),
  LocationWeather('Andir', 28, 'Cerah Berawan', Icons.wb_cloudy, Colors.lightBlue,
      -6.914, 107.578),
  LocationWeather('Bandung Kulon', 29, 'Cerah', Icons.wb_sunny, Colors.amber,
      -6.925, 107.566),
  LocationWeather('Bojongloa Kaler', 28, 'Berawan', Icons.cloud, Colors.lightBlue,
      -6.933, 107.59),
  LocationWeather('Gedebage', 27, 'Hujan Ringan', Icons.grain, Colors.blue,
      -6.955, 107.7),
  LocationWeather('Ujungberung', 26, 'Berawan', Icons.cloud, Colors.lightBlue,
      -6.912, 107.705),
  LocationWeather('Cibiru', 26, 'Hujan Ringan', Icons.grain, Colors.blue,
      -6.93, 107.722),
];

/// Locations shown on the Monitoring page.
final List<LocationWeather> monitoredLocations = allLocations.sublist(0, 4);

/// Saved notification settings. Kept in memory for now.
final List<NotificationRule> notificationRules = [
  NotificationRule(
    name: 'Berangkat kuliah',
    location: 'Coblong',
    conditions: ['Hujan', 'Suhu Tinggi', 'Angin Kencang'],
    startDate: DateTime(2026, 10, 20),
    duration: 'Selalu Aktif',
  ),
  NotificationRule(
    name: 'Jemur pakaian',
    location: 'Sukajadi',
    conditions: ['Hujan'],
    startDate: DateTime(2026, 10, 20),
    duration: 'Selalu Aktif',
  ),
];
