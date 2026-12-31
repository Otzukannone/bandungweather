import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../l10n.dart';
import '../app_colors.dart';
import '../controller.dart';
import '../data/locations.dart';
import '../models/weather.dart';
import '../models/notification_rule.dart';
import '../services/location_service.dart';
import 'bandung_radar_map.dart';
import 'hourly_panel.dart';
import 'notification_list_screen.dart';
import 'notification_receipt.dart';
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
  LatLng? gps; // the user's real position, once found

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
      gps = result.latitude == null
          ? null
          : LatLng(result.latitude!, result.longitude!);
      status = result.outsideBandung
          ? 'Di luar perkiraan wilayah Bandung. Menampilkan titik terdekat.'
          : result.error;
    });
    if (result.nearest != null) c.select(result.nearest!);
  }

  @override
  Widget build(BuildContext context) {
    final w = c.current[c.selected.name];
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('Halo, Warga Bandung! 👋'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    letterSpacing: -.6,
                    fontFamilyFallback: ['Noto Color Emoji'],
                  ),
                ),
              ),
              IconButton(
                tooltip: context.tr('Setelan'),
                onPressed: _settings,
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          Text(
            context.tr('Pantau cuaca terkini di wilayah Kota Bandung.'),
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 16),
          if (status != null)
            Card(
              child: ListTile(
                title: Text(
                  context.tr(status!),
                  style: const TextStyle(fontSize: 13),
                ),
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
                        tooltip: context.tr('Gunakan GPS'),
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
                        ? context.tr(
                            c.busy
                                ? 'Mengambil cuaca…'
                                : 'Belum ada data cuaca',
                          )
                        : "${c.error != null || !w.freshAt(nowWib()) ? context.tr('Tersimpan') : context.tr('Diperbarui')} · ${formatDate(w.time, english: context.isEnglish)}, ${clock(w.time)} WIB",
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
                              context.tr(
                                w?.condition ?? 'Cuaca belum tersedia',
                              ),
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
          // Same gap as between this panel and the small cards below.
          const SizedBox(height: 12),
          if (c.device)
            HourlyPanel(
              key: ValueKey((c.selected.name, nowWib().hour, w?.time)),
              point: c.selected,
              api: c.api,
            ),
          if (c.error != null)
            Row(
              children: [
                Expanded(child: Text(context.tr(c.error!))),
                TextButton(
                  onPressed: c.refresh,
                  child: Text(context.tr('Coba lagi')),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              _info(
                Icons.water_drop_rounded,
                context.tr('Kelembapan'),
                w == null ? null : '${w.humidity.round()}%',
                note: w == null
                    ? null
                    : context.tr(
                        w.humidity < 40
                            ? 'Kering'
                            : w.humidity <= 70
                            ? 'Nyaman'
                            : 'Lembap',
                      ),
              ),
              const SizedBox(width: 10),
              _info(
                Icons.air_rounded,
                context.tr('Kecepatan Angin'),
                w == null
                    ? null
                    : '${numeric(w.wind)} ${context.isEnglish ? 'km/h' : 'km/jam'}',
              ),
            ],
          ),
          Row(
            children: [
              _info(
                Icons.grain,
                context.tr('Curah Hujan'),
                w == null ? null : '${numeric(w.rain)} mm',
              ),
              const SizedBox(width: 10),
              _info(
                Icons.thermostat,
                context.tr('Suhu Min–Maks'),
                w == null ? null : '${w.low.round()} – ${w.high.round()}°C',
                color: Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 8), // same gap as above the map
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NotificationListScreen(controller: c),
                ),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    leading: Icon(
                      Icons.notifications_none_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 32,
                    ),
                    title: Text(
                      context.tr('Notifikasi Aktif'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    // With active rules, the receipts below say the rest.
                    subtitle: c.active.isNotEmpty
                        ? null
                        : Text(
                            context.tr(
                              c.rules.isEmpty
                                  ? 'Belum ada aturan'
                                  : 'Lihat semua aturan',
                            ),
                          ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                  for (final rule in c.active.take(3))
                    NotificationReceipt(controller: c, rule: rule),
                  if (c.active.length > 3)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                      child: Text(context.tr('Lihat semua aturan')),
                    ),
                ],
              ),
            ),
          ),
          if (c.warning != null) Text(context.tr(c.warning!)),
          const SizedBox(height: 8),
          if (c.device) BandungRadarMap(point: c.selected, api: c.api, user: gps),
          const SizedBox(height: 2),
          TextButton.icon(
            onPressed: () => detail(context, c, c.selected),
            icon: const Icon(Icons.compare_arrows_rounded),
            label: Text(context.tr('Bandingkan sumber')),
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

  void _settings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          // Saves a setting and reports a failure.
          Future<void> apply(Future<void> Function() change) async {
            final failed = context.tr('Setelan gagal disimpan');
            final messenger = ScaffoldMessenger.of(this.context);
            try {
              await change();
            } catch (_) {
              messenger.showSnackBar(SnackBar(content: Text(failed)));
            }
          }

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(context.tr('Bahasa')),
                  trailing: DropdownButton<String>(
                    value: c.language,
                    items: const [
                      DropdownMenuItem(value: 'id', child: Text('Indonesia')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (code) {
                      if (code != null) apply(() => c.changeLanguage(code));
                    },
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(context.tr('Mode gelap')),
                  value: Theme.of(context).brightness == Brightness.dark,
                  onChanged: (dark) => apply(() => c.changeTheme(dark)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _info(
    IconData icon,
    String label,
    String? value, {
    Color color = AppColors.primary,
    String? note, // short description shown beside the value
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
                  // Shrinks on narrow phones so it stays on one line.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(
                        text: value ?? '—',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        children: [
                          if (note != null)
                            TextSpan(
                              text: ' · $note',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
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
