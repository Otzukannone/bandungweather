import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'data/locations.dart';
import 'models/notification_rule.dart';
import 'models/weather.dart';
import 'services/storage.dart';
import 'services/weather_service.dart';
import 'services/alerts.dart';

class Controller extends ChangeNotifier {
  Controller({this._storage, http.Client? client, this.device = true})
    : client = client ?? http.Client();
  Storage? _storage;
  Storage get storage => _storage!;
  final http.Client client;
  final bool device;
  late final api = WeatherService(client);
  ThemeMode mode = ThemeMode.system;
  String language = 'id';
  bool initialized = false, busy = false, _repeat = false;
  String? error, warning;
  List<NotificationRule> rules = [];
  List<String> watched = [];
  List<Weather> history = [];
  Map<String, Weather> current = {};
  District selected = city;
  List<NotificationRule> get active =>
      rules.where((r) => r.status(nowWib()) == 'Aktif').toList();

  Future<void> load() async {
    try {
      _storage ??= await Storage.open();
      final theme = await storage.read('theme');
      if (theme != null) mode = ThemeMode.values.byName(theme);
      language = await storage.read('language') ?? 'id';
      rules = await storage.rules();
      watched = await storage.watched();
      await _readHistory();
      initialized = true;
      notifyListeners();
      if (device && rules.isNotEmpty) unawaited(_schedule());
      await refresh();
    } catch (_) {
      error = 'Penyimpanan tidak dapat dibuka.';
      notifyListeners();
    }
  }

  Future<void> _schedule() async {
    try {
      await Alerts.schedule();
    } catch (_) {
      warning = 'Pemantauan latar belakang belum aktif.';
      notifyListeners();
    }
  }

  Future<void> _readHistory() async {
    history = await storage.history();
    current = {for (final w in history.reversed) w.location: w};
  }

  Future<void> refresh() async {
    if (!initialized) return;
    if (busy) {
      _repeat = true;
      return;
    }
    busy = true;
    error = null;
    notifyListeners();
    try {
      final data = await api.current({
        selected.name,
        ...watched,
        ...active.map((r) => r.location),
      });
      await storage.record(data);
      await _readHistory();
      if (device) {
        try {
          await Alerts.check(storage, data);
        } catch (_) {
          warning = 'Notifikasi gagal dikirim. Periksa izin aplikasi.';
        }
      }
    } catch (_) {
      error = 'Pembaruan gagal. Periksa koneksi lalu coba lagi.';
    } finally {
      busy = false;
      notifyListeners();
      if (_repeat) {
        _repeat = false;
        unawaited(refresh());
      }
    }
  }

  void select(District place) {
    selected = place;
    notifyListeners();
    if (current[place.name]?.freshAt(nowWib()) != true) unawaited(refresh());
  }

  Future<void> watch(String name, bool add) async {
    await storage.watch(name, add);
    watched = await storage.watched();
    notifyListeners();
    if (add) unawaited(refresh());
  }

  Future<void> changeTheme(bool dark) async {
    final next = dark ? ThemeMode.dark : ThemeMode.light;
    await storage.write('theme', next.name);
    mode = next;
    notifyListeners();
  }

  Future<void> changeLanguage(String code) async {
    await storage.write('language', code);
    language = code;
    notifyListeners();
  }

  Future<void> save(NotificationRule rule) async {
    await storage.save(rule);
    rules = await storage.rules();
    warning = null;
    notifyListeners();
    if (device && isAndroid) {
      try {
        if (!await Alerts.permission(request: true)) {
          warning = 'Izin notifikasi belum aktif di Android.';
        }
        if (rule.id != null) await Alerts.plugin.cancel(id: rule.id!);
      } catch (_) {
        warning = 'Periksa izin notifikasi di Android.';
      }
      await _schedule();
    }
    notifyListeners();
    unawaited(refresh());
  }

  Future<void> delete(int id) async {
    await storage.remove(id);
    rules = await storage.rules();
    notifyListeners();
    if (device && isAndroid) {
      try {
        await Alerts.plugin.cancel(id: id);
      } catch (_) {
        warning = 'Pemberitahuan lama mungkin masih tampil.';
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    client.close();
    super.dispose();
  }
}
