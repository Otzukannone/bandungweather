import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../data/dummy_data.dart';
import '../services/location_service.dart';
import 'notification_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onDataChanged;

  const HomeScreen({super.key, required this.onDataChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LocationResult? _result; // null while searching
  bool _showWarning = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    setState(() {
      _result = null;
      _showWarning = true;
    });
    final result = await detectLocation();
    if (!mounted) return;
    setState(() {
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locations =
        notificationRules.map((rule) => rule.location).toSet().join(', ');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Halo, Warga Bandung! 👋',
          style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.text),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pantau cuaca terkini di wilayah\nKota Bandung.',
          style: TextStyle(fontSize: 15, color: AppColors.text),
        ),
        const SizedBox(height: 16),
        if (_result?.outsideBandung == true && _showWarning) _warningPanel(),
        _locationStatus(),
        _weatherCard(),
        const SizedBox(height: 12),
        Row(
          children: [
            _infoCard(Icons.water_drop, Colors.blue, 'Kelembapan', '76 %'),
            const SizedBox(width: 8),
            _infoCard(Icons.air, Colors.blue, 'Kecepatan Angin', '12 km/jam'),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            _infoCard(Icons.grain, Colors.blue, 'Curah Hujan', '0 mm'),
            const SizedBox(width: 8),
            _infoCard(
                Icons.thermostat, Colors.red, 'Suhu Min-Maks', '24 – 30°C'),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.notifications_none,
                color: AppColors.primary, size: 32),
            title: const Text('Notifikasi Aktif',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(locations.isEmpty ? 'Belum ada' : locations),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const NotificationListScreen()),
              );
              widget.onDataChanged();
            },
          ),
        ),
      ],
    );
  }

  Widget _warningPanel() {
    return Card(
      color: Colors.amber.shade100,
      child: ListTile(
        leading: const Icon(Icons.warning, color: Colors.deepOrange, size: 32),
        title: const Text('Anda bukan di daerah Bandung!',
            style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
            'Menampilkan cuaca lokasi terdekat: ${_result!.nearest!.name}.'),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Tutup',
          onPressed: () => setState(() => _showWarning = false),
        ),
      ),
    );
  }

  Widget _locationStatus() {
    final text = _result == null
        ? 'Mencari lokasi Anda...'
        : _result!.error ?? 'Lokasi terdeteksi';

    return Row(
      children: [
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        TextButton.icon(
          onPressed: _result == null ? null : _loadLocation,
          icon: const Icon(Icons.my_location, size: 16),
          label: const Text('Perbarui'),
        ),
      ],
    );
  }

  Widget _weatherCard() {
    final place = _result?.nearest;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.light],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white),
              const SizedBox(width: 4),
              Text(place == null ? 'Kota Bandung' : '${place.name}, Bandung',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Diperbarui: 20 Okt 2026, 14:30',
              style: TextStyle(color: Colors.white, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${place?.temperature ?? 28}°C',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold)),
                  Text(place?.condition ?? 'Berawan',
                      style: const TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
              Icon(place?.icon ?? Icons.cloud, color: Colors.white, size: 96),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoCard(IconData icon, Color color, String label, String value) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11)),
                    const SizedBox(height: 2),
                    Text(value,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
