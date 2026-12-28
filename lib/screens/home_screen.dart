import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../controller.dart';
import '../data/locations.dart';
import '../models/weather.dart';
import '../models/notification_rule.dart';
import '../services/location_service.dart';
import 'notification_list_screen.dart';
import 'weather_detail.dart';

class HomeScreen extends StatefulWidget {
  final Controller controller;
  const HomeScreen({super.key, required this.controller});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Controller get c => widget.controller;
  String? status;
  bool locating = false;
  int attempt = 0;

  @override
  void initState() {
    super.initState();
    if (c.device && !kIsWeb) _detect();
  }

  Future<void> _detect() async {
    final token = ++attempt;
    setState(() {
      locating = true;
      status = null;
    });
    final result = await detectLocation();
    if (!mounted || token != attempt) return;
    setState(() {
      locating = false;
      status = result.outsideBandung
          ? 'Di luar perkiraan wilayah Bandung. Menampilkan titik terdekat.'
          : result.error;
    });
    if (result.nearest != null) c.select(result.nearest!);
  }

  @override
  Widget build(BuildContext context) {
    final w = c.current[c.selected.name];
    final dark = Theme.of(context).brightness == Brightness.dark;
    final places = c.active.map((r) => r.location).toSet().join(', ');
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Halo, Warga Bandung! 👋',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    letterSpacing: -.6,
                    fontFamilyFallback: ['Noto Color Emoji'],
                  ),
                ),
              ),
              IconButton(
                tooltip: dark ? 'Mode terang' : 'Mode gelap',
                onPressed: () async {
                  try {
                    await c.changeTheme(!dark);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tema gagal disimpan')),
                      );
                    }
                  }
                },
                icon: Icon(
                  dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
              ),
            ],
          ),
          const Text(
            'Pantau cuaca terkini di wilayah Kota Bandung.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 16),
          if (status != null)
            Card(
              child: ListTile(
                title: Text(status!, style: const TextStyle(fontSize: 13)),
                leading: const Icon(Icons.location_off_outlined),
                trailing: IconButton(
                  onPressed: () => setState(() => status = null),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 10, 14, 19),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF0866C7),
                  Color(0xFF0083DC),
                  Color(0xFF139DED),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: DefaultTextStyle(
              style: DefaultTextStyle.of(context).style
                  .copyWith(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<District>(
                            value: c.selected,
                            isExpanded: true,
                            iconEnabledColor: Colors.white,
                            dropdownColor: Theme.of(context)
                                .colorScheme
                                .surface,
                            menuMaxHeight: 390,
                            selectedItemBuilder: (ctx) => [
                              for (final d in allLocations)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    d == city ? 'Kota Bandung' : d.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                            items: [
                              for (final d in allLocations)
                                DropdownMenuItem(value: d, child: Text(d.name)),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              attempt++;
                              setState(() {
                                status = null;
                                locating = false;
                              });
                              c.select(value);
                            },
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Gunakan GPS',
                        onPressed: locating ? null : _detect,
                        icon: Icon(
                          locating
                              ? Icons.location_searching
                              : Icons.my_location,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    w == null
                        ? (c.busy ? 'Mengambil cuaca…' : 'Belum ada data cuaca')
                        : "${c.error != null || !w.freshAt(nowWib()) ? 'Tersimpan' : 'Diperbarui'} · ${formatDate(w.time)}, ${clock(w.time)} WIB",
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              child: Text(
                                w == null ? '—°C' : '${w.temp.round()}°C',
                                style: const TextStyle(
                                  fontSize: 52,
                                  height: 1.12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1,
                                ),
                              ),
                            ),
                            Text(
                              w?.condition ?? 'Cuaca belum tersedia',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        w?.icon ?? Icons.cloud_outlined,
                        color: w?.code == 0
                            ? Colors.amber.shade300
                            : Colors.white,
                        size: 86,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (c.busy) const LinearProgressIndicator(minHeight: 2),
          if (c.error != null)
            Row(
              children: [
                Expanded(child: Text(c.error!)),
                TextButton(
                  onPressed: c.refresh,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              _info(
                Icons.water_drop_rounded,
                'Kelembapan',
                w == null ? null : '${w.humidity.round()}%',
              ),
              const SizedBox(width: 10),
              _info(
                Icons.air_rounded,
                'Kecepatan Angin',
                w == null ? null : '${numeric(w.wind)} km/jam',
              ),
            ],
          ),
          Row(
            children: [
              _info(
                Icons.grain,
                'Curah Hujan',
                w == null ? null : '${numeric(w.rain)} mm',
              ),
              const SizedBox(width: 10),
              _info(
                Icons.thermostat,
                'Suhu Min–Maks',
                w == null ? null : '${w.low.round()} – ${w.high.round()}°C',
                color: Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.notifications_none_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 32,
              ),
              title: const Text(
                'Notifikasi Aktif',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                places.isNotEmpty
                    ? places
                    : c.rules.isEmpty
                    ? 'Belum ada aturan'
                    : 'Lihat semua aturan',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NotificationListScreen(controller: c),
                ),
              ),
            ),
          ),
          if (c.warning != null) Text(c.warning!),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => detail(context, c, c.selected),
                  icon: const Icon(Icons.compare_arrows_rounded),
                  label: const Text('Bandingkan sumber'),
                ),
              ),
              IconButton(
                tooltip: 'Perbarui cuaca',
                onPressed: c.busy ? null : c.refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          Text(
            'Open-Meteo · ${c.selected.village}, ${c.selected.name}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _info(
    IconData icon,
    String label,
    String? value, {
    Color color = AppColors.primary,
  }) => Expanded(
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    value ?? '—',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
