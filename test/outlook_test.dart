import 'package:bandung_weather/models/outlook.dart';
import 'package:bandung_weather/services/weather_service.dart';
import 'package:bandung_weather/data/locations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart';

void main() {
  test('OpenWeather uses metric units, converts UTC, and skips calls without a key', () async {
    int calls = 0;
    final api = WeatherService(
      MockClient((r) async {
        calls++;
        expect(r.url.queryParameters['units'], 'metric');
        return Response(
          '{"dt":0,"main":{"temp":27},"weather":[{"description":"cerah"}]}',
          200,
        );
      }),
    );
    expect(await api.openWeather(city, key: ''), contains('API key'));
    expect(calls, 0);
    expect(await api.openWeather(city, key: 'demo'), contains('07:00 WIB'));
    expect(calls, 1);
  });

  test(
    'WIB timeline crosses midnight and skips missing rain probabilities',
    () {
      final now = DateTime.utc(2026, 12, 31, 23);
      final data = {
        'hourly': {
          'time': List.generate(
            16,
            (i) =>
                now.add(Duration(hours: i)).toIso8601String().substring(0, 16),
          ),
          'temperature_2m': List.filled(16, 25),
          'weather_code': List.filled(16, 61),
          'precipitation_probability': List.generate(
            16,
            (i) => i == 2 ? null : 0,
          ),
        },
      };
      final hours = parseHours(data, now);
      expect(hours.length, 12);
      expect(hours.first.time, DateTime.utc(2027));
      expect(hours[1].time.hour, 2);
      expect(hours.first.rain, 0);
    },
  );
  test('Cloud cells retain their coordinates and ignore missing values', () {
    final grid = List.generate(
      cloudCenters.length,
      (i) => {
        'current': {
          'time': '2026-12-30T17:00',
          'cloud_cover': i == 0 ? null : i,
        },
      },
    );
    final samples = parseClouds(grid);
    expect(samples.first.center, cloudCenters[1]);
    expect(samples.first.percent, 1);
    expect(() => parseClouds([]), throwsFormatException);
  });
  test('ECMWF request selects IFS and displays WIB', () async {
    final service = WeatherService(
      MockClient((request) async {
        expect(request.url.queryParameters['models'], 'ecmwf_ifs025');
        return Response(
          '{"current":{"temperature_2m":25,"time":"2026-12-30T17:00","wind_speed_10m":8}}',
          200,
        );
      }),
    );
    expect(await service.ecmwf(city), contains('17:00 WIB'));
  });
}
