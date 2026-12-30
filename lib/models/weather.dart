import 'package:flutter/material.dart';

/// UTC digunakan sebagai wadah angka kalender WIB agar zona perangkat tidak menggeser jam.
DateTime nowWib() => DateTime.now().toUtc().add(const Duration(hours: 7));
String clock(DateTime time) => time.toIso8601String().substring(11, 16);
String numeric(num n) =>
    n.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',');

class Weather {
  final String location;
  final DateTime time;
  final double temp, humidity, wind, rain, low, high;
  final int code;
  const Weather(
    this.location,
    this.time,
    this.temp,
    this.humidity,
    this.wind,
    this.rain,
    this.low,
    this.high,
    this.code,
  );

  bool freshAt(DateTime now) =>
      !time.isAfter(now) && now.difference(time) < const Duration(hours: 1);

  String get condition => weatherLabel(code);
  IconData get icon => weatherIcon(code);

  Map<String, Object?> toRow() => {
    'location': location,
    'time': time.toIso8601String(),
    'temp': temp,
    'humidity': humidity,
    'wind': wind,
    'rain': rain,
    'low': low,
    'high': high,
    'code': code,
  };
  factory Weather.fromRow(Map<String, Object?> r) => Weather(
    r['location'] as String,
    DateTime.parse(r['time'] as String),
    r['temp'] as double,
    r['humidity'] as double,
    r['wind'] as double,
    r['rain'] as double,
    r['low'] as double,
    r['high'] as double,
    r['code'] as int,
  );
}

String weatherLabel(int code) => switch (code) {
  0 => 'Cerah',
  1 || 2 => 'Cerah Berawan',
  3 => 'Berawan',
  45 || 48 => 'Berkabut',
  >= 51 && <= 57 => 'Gerimis',
  61 || 80 => 'Hujan Ringan',
  63 || 81 => 'Hujan Sedang',
  65 || 82 => 'Hujan Lebat',
  >= 95 => 'Badai Petir',
  _ => 'Cuaca lain',
};
IconData weatherIcon(int code) => switch (code) {
  0 => Icons.wb_sunny_rounded,
  1 || 2 => Icons.wb_cloudy_rounded,
  45 || 48 => Icons.foggy,
  >= 95 => Icons.thunderstorm_rounded,
  >= 51 => Icons.water_drop_rounded,
  _ => Icons.cloud_rounded,
};
