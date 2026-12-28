import 'dart:io';
import 'dart:convert';

import 'package:bandung_weather/controller.dart';
import 'package:bandung_weather/data/locations.dart';
import 'package:bandung_weather/models/weather.dart';
import 'package:bandung_weather/models/notification_rule.dart';
import 'package:bandung_weather/services/storage.dart';
import 'package:bandung_weather/services/weather_service.dart';
import 'package:bandung_weather/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;

NotificationRule rule({
  int? id,
  String name = 'Hujan',
  String duration = '1 Hari',
}) => NotificationRule(
  id: id,
  name: name,
  location: 'Coblong',
  conditions: ['Hujan', 'Suhu Tinggi', 'Suhu Rendah', 'Angin Kencang'],
  startDate: DateTime(2026, 1, 31),
  duration: duration,
);
final time = DateTime.utc(2026, 1, 31, 13);
final w = Weather('Coblong', time, 32, 72, 25, 1, 20, 32, 61);

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late Storage db;
  Future<Storage> open() => Storage.open(
    factory: databaseFactoryFfiNoIsolate,
    path: '${dir.path}/test.db',
  );
  setUp(() async {
    dir = Directory.systemTemp.createTempSync();
    db = await open();
  });
  tearDown(() async {
    await db.db.close();
    dir.deleteSync(recursive: true);
  });

  test(
    'SQLite: tambah, baca, ubah, tutup, buka, hapus dan buka kembali',
    () async {
      final id = await db.save(rule());
      expect((await db.rules()).single.name, 'Hujan');
      await db.save(rule(id: id, name: "Pagi 'A'"));
      await db.watch('Coblong', false);
      await db.watch('Cibiru', true);
      await db.write('theme', 'dark');
      await db.record([w]);
      await db.record([w]);
      await db.db.close();
      db = await open();
      final item = (await db.rules()).single;
      expect(item.name, "Pagi 'A'");
      expect(item.id, id);
      expect(item.conditions, rule().conditions);
      expect(await db.watched(), contains('Cibiru'));
      expect(await db.watched(), isNot(contains('Coblong')));
      expect(await db.read('theme'), 'dark');
      expect((await db.history()).single.toRow(), w.toRow());
      await db.remove(id);
      await db.db.close();
      db = await open();
      expect(await db.rules(), isEmpty);
    },
  );
  test(
    'Aturan hanya aktif pada rentang tanggal WIB dan memenuhi ambang inklusif',
    () {
      expect(rule().matches(w, time), [
        'Hujan',
        'Suhu Tinggi',
        'Angin Kencang',
      ]);
      expect(rule().matches(w, time.add(const Duration(hours: 1))), isEmpty);
      expect(rule().status(DateTime.utc(2026, 1, 30, 23, 59)), 'Terjadwal');
      expect(rule().status(DateTime.utc(2026, 2, 1)), 'Selesai');
      expect(rule(duration: '1 Minggu').end, DateTime.utc(2026, 2, 7));
      expect(rule(duration: '1 Bulan').end, DateTime.utc(2026, 3, 1));
      expect(rule(duration: 'Selalu Aktif').end, isNull);
      expect(
        rule().matches(
          Weather('Coblong', time, 20, 90, 24.9, 0.9, 20, 22, 2),
          time,
        ),
        ['Suhu Rendah'],
      );
      expect(
        rule().matches(
          Weather('Cibiru', time, 20, 90, 24.9, 0.9, 20, 22, 2),
          time,
        ),
        isEmpty,
      );
    },
  );
  test('Mode offline mempertahankan cache dan CRUD', () async {
    await db.record([w]);
    final c = Controller(
      storage: db,
      device: false,
      client: MockClient((_) async => http.Response('offline', 503)),
    );
    await c.load();
    expect(c.error, isNotNull);
    expect(c.current['Coblong']?.temp, 32);
    await c.save(rule());
    expect(c.rules.single.name, 'Hujan');
    await c.delete(c.rules.single.id!);
    expect(c.rules, isEmpty);
  });
  test('Titik referensi dan batas perkiraan GPS', () {
    expect(districts.length, 30);
    for (final place in allLocations) {
      expect(findNearest(place.latitude, place.longitude), place);
      expect(isInsideBandung(place.latitude, place.longitude), isTrue);
    }
    expect(isInsideBandung(-6.2, 106.81), isFalse);
  });
  test('Tiga sumber dipisah, waktu lokal dan lokasi sesuai', () async {
    final point = allLocations.first;
    final service = WeatherService(
      MockClient((req) async {
        if (req.url.host == 'api.bmkg.go.id') {
          expect(req.url.queryParameters['adm4'], point.code);
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'cuaca': [
                    [
                      {
                        'local_datetime': nowWib().toIso8601String().substring(
                          0,
                          19,
                        ),
                        't': 26,
                        'weather_desc': 'Berawan',
                      },
                    ],
                  ],
                },
              ],
            }),
            200,
          );
        }
        if (req.url.host == 'api.weatherapi.com') {
          return http.Response(
            '{"current":{"temp_c":26.5,"last_updated_epoch":0,"condition":{"text":"Cerah"}}}',
            200,
          );
        }
        Map sample(int t) => {
          'current': {
            'temperature_2m': t,
            'wind_speed_10m': 8,
            'relative_humidity_2m': 78,
            'weather_code': 2,
            'precipitation': 0,
            'time': '2026-12-01T12:15',
          },
          'daily': {
            'temperature_2m_min': [21],
            'temperature_2m_max': [30],
          },
        };
        return http.Response(jsonEncode([sample(25), sample(28)]), 200);
      }),
    );
    final values = await service.current(['Coblong', 'Sukajadi']);
    expect(values.last.location, 'Sukajadi');
    expect(values.last.temp, 28);
    expect(clock(values.first.time), '12:15');
    expect(await service.bmkg(point), contains('Berawan'));
    expect(await service.weatherApi(point, key: 'test'), contains('07:00 WIB'));
    expect(await service.weatherApi(point, key: ''), contains('API key'));
  });
}
