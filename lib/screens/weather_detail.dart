import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import '../data/locations.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

Future<void> detail(BuildContext context, Controller c, District point) {
  final bmkg = c.api.bmkg(point);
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
          Text('Titik acuan di Kelurahan ${point.village}'),
          const SizedBox(height: 16),
          const Text(
            'Perbandingan cuaca',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(w?.icon ?? Icons.cloud_off_outlined),
            title: const Text('Open-Meteo • kondisi terkini'),
            subtitle: Text(
              w == null
                  ? 'Belum ada data'
                  : '${numeric(w.temp)}°C · ${w.condition}\n${stamp(w.time)}${c.error != null || !w.freshAt(nowWib()) ? ' • tersimpan' : ''}',
            ),
          ),
          _source('BMKG • prakiraan terdekat', bmkg, Icons.schedule),
          _source('WeatherAPI • kondisi terkini', other, Icons.public),
          const Divider(),
          const Text(
            'Jam dan model cuaca tiap sumber dapat berbeda. Peringatan menggunakan data Open-Meteo.',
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
                      const SnackBar(content: Text('Lokasi gagal dihapus')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.remove_circle_outline),
              label: const Text('Hapus dari Monitoring'),
            ),
        ],
      ),
    ),
  );
}

Widget _source(String label, Future<String> future, IconData icon) => ListTile(
  contentPadding: EdgeInsets.zero,
  leading: Icon(icon),
  title: Text(label),
  subtitle: FutureBuilder<String>(
    future: future,
    builder: (context, s) => Text(
      s.hasError ? 'Sumber tidak tersedia' : s.data ?? 'Mengambil data…',
    ),
  ),
);
