import 'package:flutter/material.dart';

import '../l10n.dart';
import '../app_colors.dart';
import '../data/locations.dart';
import '../controller.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import 'weather_detail.dart';

class MonitoringScreen extends StatefulWidget {
  final Controller controller;
  const MonitoringScreen({super.key, required this.controller});
  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  Controller get c => widget.controller;
  bool history = false;
  String query = '';
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final available =
        allLocations.where((p) => !c.watched.contains(p.name)).toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    final name = await showDialog<String>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text(context.tr('Tambah Lokasi')),
        children: [
          for (final place in available)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, place.name),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Text(place.name),
            ),
        ],
      ),
    );
    if (name == null || !mounted) return;
    try {
      search.clear();
      setState(() => query = '');
      await c.watch(name, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.tr('Lokasi gagal disimpan'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool match(String name) => name.toLowerCase().contains(query);
    final names = c.watched.where(match).toList();
    final rows = c.history.where((r) => match(r.location)).toList();
    final count = history ? rows.length : names.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Column(
        children: [
          Text(
            context.tr('Monitoring'),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
          ),
          const SizedBox(height: 16),
          Row(children: [_tab(false), const SizedBox(width: 8), _tab(true)]),
          const SizedBox(height: 12),
          TextField(
            controller: search,
            onChanged: (v) => setState(() => query = v.toLowerCase().trim()),
            decoration: InputDecoration(
              hintText: context.tr('Cari kecamatan'),
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        search.clear();
                        setState(() => query = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          if (c.busy) const LinearProgressIndicator(minHeight: 2),
          if (c.error != null && !history)
            TextButton(
              onPressed: c.refresh,
              child: Text(context.tr('Data belum diperbarui • Coba lagi')),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: c.refresh,
              child: ListView.builder(
                key: ValueKey(history),
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: count == 0 ? 1 : count,
                itemBuilder: (context, i) {
                  if (count == 0) {
                    return Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        query.isNotEmpty
                            ? context.tr('Kecamatan tidak ditemukan')
                            : history
                            ? context.tr('Belum ada riwayat cuaca.')
                            : context.tr('Belum ada lokasi pantauan.'),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  final name = history ? rows[i].location : names[i];
                  final w = history ? rows[i] : c.current[name];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      leading: Icon(
                        w?.icon ?? Icons.cloud_off_outlined,
                        color: w?.code == 0 ? Colors.amber : AppColors.light,
                        size: 36,
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        w == null
                            ? (c.busy ? context.tr('Memuat…') : context.tr('Data belum tersedia'))
                            : "${numeric(w.temp)}°C · ${context.tr(w.condition)}${history
                                  ? '\n${stamp(w.time)}'
                                  : c.error != null || !w.freshAt(nowWib())
                                  ? ' • ${context.tr('tersimpan')}'
                                  : ''}",
                      ),
                      trailing: history
                          ? null
                          : const Icon(Icons.chevron_right),
                      onTap: history
                          ? null
                          : () => detail(context, c, districts[name]!),
                    ),
                  );
                },
              ),
            ),
          ),
          if (!history)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: c.watched.length < allLocations.length
                      ? _add
                      : null,
                  icon: const Icon(Icons.add),
                  label: Text(
                    c.watched.length < allLocations.length
                        ? context.tr('Tambah Lokasi')
                        : context.tr('Semua lokasi dipantau'),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.all(14),
                    side: const BorderSide(color: AppColors.light),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                context.tr('Riwayat pengambilan data Open-Meteo'),
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tab(bool value) => Expanded(
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: value == history
            ? AppColors.primary
            : Theme.of(context).colorScheme.surface,
        foregroundColor: value == history
            ? Colors.white
            : Theme.of(context).colorScheme.onSurface,
      ),
      onPressed: () => setState(() => history = value),
      child: Text(context.tr(value ? 'Riwayat' : 'Monitoring')),
    ),
  );
}
