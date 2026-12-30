import 'package:flutter/material.dart';

import '../l10n.dart';
import '../controller.dart';
import '../data/locations.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

Future<void> detail(BuildContext context, Controller c, District point) {
  final bmkg = c.api.bmkg(point);
  final european = c.api.ecmwf(point);
  final extra = c.api.openWeather(point);
  final other = c.api.weatherApi(point);
  final w = c.current[point.name];
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            point.name,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text('${context.tr('Titik acuan di Kelurahan')} ${point.village}'),
          const SizedBox(height: 16),
          Text(
            context.tr('Perbandingan cuaca'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(w?.icon ?? Icons.cloud_off_outlined),
            title: Text(context.tr('Open-Meteo • kondisi terkini')),
            subtitle: Text(
              w == null
                  ? context.tr('Belum ada data')
                  : '${numeric(w.temp)}°C · ${context.tr(w.condition)}\n${stamp(w.time)}${c.error != null || !w.freshAt(nowWib()) ? ' • ${context.tr('tersimpan')}' : ''}',
            ),
          ),
          _source('BMKG • prakiraan terdekat', bmkg, Icons.schedule),
          _source('ECMWF IFS · Open-Meteo', european, Icons.air),
          _source('OpenWeather', extra, Icons.cloud_outlined),
          _source('WeatherAPI • kondisi terkini', other, Icons.public),
          const Divider(),
          Text(
            context.tr(
              'Jam dan model cuaca tiap sumber dapat berbeda. Peringatan menggunakan data Open-Meteo.',
            ),
          ),
          const SizedBox(height: 12),
          if (c.watched.contains(point.name))
            TextButton.icon(
              onPressed: () async {
                try {
                  await c.watch(point.name, false);
                  if (context.mounted) Navigator.pop(context);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(context.tr('Lokasi gagal dihapus')),
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.remove_circle_outline),
              label: Text(context.tr('Hapus dari Monitoring')),
            ),
        ],
      ),
    ),
  );
}

Widget _source(String label, Future<String> future, IconData icon) => ListTile(
  contentPadding: EdgeInsets.zero,
  leading: Icon(icon),
  title: Builder(builder: (context) => Text(context.tr(label))),
  subtitle: FutureBuilder<String>(
    future: future,
    builder: (context, s) => Text(
      s.hasError
          ? context.tr('Sumber tidak tersedia')
          : context.tr(s.data ?? 'Mengambil data…'),
    ),
  ),
);
