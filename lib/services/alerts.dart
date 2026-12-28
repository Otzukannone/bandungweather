import 'browser_stub.dart'
    if (dart.library.js_interop) 'browser_notifications.dart'
    as browser;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import 'package:http/http.dart' as http;

import '../models/weather.dart';
import '../models/notification_rule.dart';
import 'storage.dart';
import 'weather_service.dart';

bool get isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
const job = 'bandung_weather_check';

@pragma('vm:entry-point')
void dispatcher() {
  Workmanager().executeTask((task, input) async {
    final client = http.Client();
    try {
      final store = await Storage.open();
      final places = (await store.rules())
          .where((r) => r.status(nowWib()) == 'Aktif')
          .map((r) => r.location)
          .toSet();
      if (places.isEmpty) return true;
      final values = await WeatherService(client).current(places);
      await store.record(values);
      await Alerts.check(store, values);
      return true;
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  });
}

class Alerts {
  static final plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_weather'),
      ),
    );
  }

  static Future<void> schedule() async {
    if (!isAndroid) return;
    await Workmanager().initialize(dispatcher);
    await Workmanager().registerPeriodicTask(
      job,
      job,
      frequency: const Duration(minutes: 30),
      initialDelay: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  static Future<bool> permission({bool request = false}) async {
    if (kIsWeb) return browser.allowed(request: request);
    if (!isAndroid) return false;
    await init();
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!;
    if (request) await android.requestNotificationsPermission();
    return await android.areNotificationsEnabled() ?? false;
  }

  static const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'cuaca_bandung',
      'Peringatan cuaca',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<bool> testDelivery() async {
    if (!await permission(request: true)) return false;
    if (kIsWeb) {
      browser.show(
        0,
        'BandungWeather • Uji notifikasi',
        'Notifikasi Chrome aktif. Ini adalah pesan uji.',
      );
      return true;
    }
    await plugin.show(
      id: 0,
      title: 'BandungWeather • Uji notifikasi',
      body: 'Notifikasi perangkat aktif. Ini adalah pesan uji.',
      notificationDetails: details,
    );
    return true;
  }

  static Future<void> check(Storage store, List<Weather> values) async {
    if ((!isAndroid && !kIsWeb) || values.isEmpty) return;
    final rows = await store.db.query('rules');
    if (rows.isEmpty || !await permission()) return;
    final latest = {for (final w in values) w.location: w};
    for (final row in rows) {
      final rule = NotificationRule.fromRow(row);
      final weather = latest[rule.location];
      if (weather == null) continue;
      final hits = rule.matches(weather, nowWib());
      if (hits.isEmpty) continue;
      // Satu klaim atomik mencegah duplikasi dari UI dan worker.
      final now = DateTime.now().millisecondsSinceEpoch;
      final n = await store.db.rawUpdate(
        '''UPDATE rules SET lastAlert=?
        WHERE id=? AND revision=? AND (lastAlert IS NULL OR lastAlert<=?)''',
        [
          now,
          rule.id,
          row['revision'],
          now - const Duration(hours: 2).inMilliseconds,
        ],
      );
      if (n != 1) continue;
      try {
        final title = '${rule.name} • ${rule.location}';
        final body =
            "${hits.join(', ')} · ${numeric(weather.temp)}°C · ${clock(weather.time)} WIB";
        if (kIsWeb) {
          browser.show(rule.id!, title, body);
        } else {
          await plugin.show(
            id: rule.id!,
            title: title,
            body: body,
            notificationDetails: details,
          );
        }
      } catch (_) {
        await store.db.rawUpdate(
          'UPDATE rules SET lastAlert=NULL WHERE id=? AND lastAlert=?',
          [rule.id, now],
        );
        rethrow;
      }
    }
  }
}
