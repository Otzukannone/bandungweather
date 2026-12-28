import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/locations.dart';
import '../models/weather.dart';

const weatherKey = String.fromEnvironment('WEATHER_API_KEY');

class WeatherService {
  final http.Client client;
  WeatherService(this.client);

  Future<dynamic> _get(Uri url) async {
    final response = await client.get(url).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw const FormatException('Sumber tidak tersedia');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<Weather>> current(Iterable<String> locations) async {
    final points = locations.toSet().map((n) => districts[n]!).toList();
    if (points.isEmpty) return [];
    final data = await _get(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': points.map((p) => p.latitude).join(','),
        'longitude': points.map((p) => p.longitude).join(','),
        'current': 'temperature_2m,relative_humidity_2m,precipitation,wind_speed_10m,weather_code',
        'daily': 'temperature_2m_min,temperature_2m_max',
        'timezone': 'Asia/Jakarta',
        'forecast_days': '1',
        'wind_speed_unit': 'kmh',
      }),
    );
    final rows = data is List ? data : [data];
    if (rows.length != points.length) {
      throw const FormatException('Jumlah titik tidak sesuai');
    }
    final result = <Weather>[];
    for (var i = 0; i < points.length; i++) {
      final c = rows[i]['current'], d = rows[i]['daily'];
      double number(dynamic n) => (n as num).toDouble();
      result.add(
        Weather(
          points[i].name,
          DateTime.parse("${c['time']}Z"),
          number(c['temperature_2m']),
          number(c['relative_humidity_2m']),
          number(c['wind_speed_10m']),
          number(c['precipitation']),
          number(d['temperature_2m_min'][0]),
          number(d['temperature_2m_max'][0]),
          c['weather_code'] as int,
        ),
      );
    }
    return result;
  }

  Future<String> bmkg(District point) async {
    final json = await _get(
      Uri.https('api.bmkg.go.id', '/publik/prakiraan-cuaca', {
        'adm4': point.code,
      }),
    );
    final slots = (json['data'][0]['cuaca'] as List)
        .expand((day) => day as List)
        .toList();
    final now = nowWib();
    DateTime time(dynamic s) => DateTime.parse("${s['local_datetime']}Z");
    slots.sort(
      (a, b) =>
          time(a)
              .difference(now)
              .abs()
              .compareTo(time(b).difference(now).abs()),
    );
    final slot = slots.first;
    if (time(slot).difference(now).abs() > const Duration(hours: 4)) {
      throw const FormatException();
    }
    return "${numeric(slot['t'])}°C · ${slot['weather_desc']}\n${stamp(time(slot))}";
  }

  Future<String> weatherApi(District point, {String key = weatherKey}) async {
    if (key.isEmpty) return 'Belum diaktifkan • API key diperlukan';
    final json = await _get(
      Uri.https('api.weatherapi.com', '/v1/current.json', {
        'key': key,
        'q': '${point.latitude},${point.longitude}',
        'lang': 'id',
      }),
    );
    final c = json['current'];
    final t = DateTime.fromMillisecondsSinceEpoch(
      c['last_updated_epoch'] * 1000,
      isUtc: true,
    ).add(const Duration(hours: 7));
    return "${numeric(c['temp_c'])}°C · ${c['condition']['text']}\n${stamp(t)}";
  }
}

String stamp(DateTime t) => '${t.day}/${t.month}/${t.year} · ${clock(t)} WIB';
