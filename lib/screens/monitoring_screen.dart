import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../data/dummy_data.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  bool _showHistory = false;

  void _addLocation() {
    final available = allLocations
        .where((location) => !monitoredLocations.contains(location))
        .toList();

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua lokasi sudah ditambahkan')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Tambah Lokasi'),
        children: [
          for (final location in available)
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(dialogContext);
                setState(() {
                  monitoredLocations.add(location);
                });
              },
              child: Text(location.name),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Center(
          child: Text('Monitoring',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _tabButton('Monitoring', false),
            const SizedBox(width: 8),
            _tabButton('Riwayat', true),
          ],
        ),
        const SizedBox(height: 12),
        if (_showHistory) ..._historyList() else ..._locationList(),
      ],
    );
  }

  Widget _tabButton(String label, bool isHistory) {
    final selected = _showHistory == isHistory;
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? AppColors.primary : Colors.white,
          foregroundColor: selected ? Colors.white : AppColors.text,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: () {
          setState(() {
            _showHistory = isHistory;
          });
        },
        child: Text(label),
      ),
    );
  }

  List<Widget> _locationList() {
    return [
      for (final location in monitoredLocations)
        Card(
          child: ListTile(
            leading: Icon(location.icon, color: location.color, size: 36),
            title: Text(location.name,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle:
                Text('${location.temperature}°C · ${location.condition}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(location.name),
                  content: Text(
                      'Suhu: ${location.temperature}°C\nKondisi: ${location.condition}'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _addLocation,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Lokasi'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: const BorderSide(color: AppColors.light),
        ),
      ),
    ];
  }

  // Sample history, to be replaced with API data later.
  List<Widget> _historyList() {
    const history = [
      ['19 Okt 2026', '29°C · Cerah Berawan'],
      ['18 Okt 2026', '26°C · Hujan Ringan'],
      ['17 Okt 2026', '27°C · Berawan'],
    ];

    return [
      for (final item in history)
        Card(
          child: ListTile(
            leading: const Icon(Icons.history, color: AppColors.primary),
            title: Text(item[0]),
            subtitle: Text('Kota Bandung · ${item[1]}'),
          ),
        ),
    ];
  }
}
