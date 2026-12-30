import 'package:latlong2/latlong.dart';

typedef Hour = ({DateTime time, double temp, int rain, int code});
typedef Cloud = ({LatLng center, int percent, DateTime time});

List<Hour> parseHours(dynamic data, DateTime now) {
  final hourly = data['hourly'];
  final result = <Hour>[];
  final times = hourly['time'] as List;
  for (int i = 0; i < times.length && result.length < 12; i++) {
    final time = DateTime.parse('${times[i]}Z');
    if (!time.isAfter(now)) continue;
    final temp = hourly['temperature_2m'][i],
        rain = hourly['precipitation_probability'][i],
        code = hourly['weather_code'][i];
    if (temp is num && rain is num && code is int && rain >= 0 && rain <= 100) {
      result.add((
        time: time,
        temp: temp.toDouble(),
        rain: rain.round(),
        code: code,
      ));
    }
  }
  if (result.isEmpty) throw const FormatException('No upcoming hours');
  return result;
}

final cloudCenters = [
  for (var y = 0; y < 5; y++)
    for (var x = 0; x < 6; x++) LatLng(-7.34 + y * 0.16, 107.16 + x * 0.16),
];

List<Cloud> parseClouds(List data) {
  if (data.length != cloudCenters.length) {
    throw const FormatException('Missing cloud samples');
  }
  final result = <Cloud>[];
  for (final (i, row) in data.indexed) {
    final c = row['current'];
    final value = c['cloud_cover'];
    if (value is num && value >= 0 && value <= 100) {
      result.add((
        center: cloudCenters[i],
        percent: value.round(),
        time: DateTime.parse("${c['time']}Z"),
      ));
    }
  }
  if (result.isEmpty) throw const FormatException('No cloud data');
  return result;
}
