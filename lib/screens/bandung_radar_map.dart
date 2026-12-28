import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class BandungRadarMap extends StatefulWidget {
  const BandungRadarMap({super.key});

  @override
  State<BandungRadarMap> createState() => _BandungRadarMapState();
}

enum _RadarLayer { rain, clouds }

class _BandungRadarMapState extends State<BandungRadarMap> {
  static final _bandungRaya = LatLngBounds(
    LatLng(-7.08, 107.42),
    LatLng(-6.72, 107.82),
  );

  static final _focusPolygon = [
    const LatLng(-6.75, 107.48),
    const LatLng(-6.72, 107.63),
    const LatLng(-6.76, 107.77),
    const LatLng(-6.92, 107.79),
    const LatLng(-7.08, 107.72),
    const LatLng(-7.06, 107.53),
    const LatLng(-6.91, 107.43),
  ];

  _RadarLayer _selectedLayer = _RadarLayer.rain;
  bool _showBoundary = true;
  String? _radarUrl;
  String? _cloudUrl;
  String? _error;
  DateTime? _updatedAt;

  @override
  void initState() {
    super.initState();
    _loadLiveLayers();
  }

  Future<void> _loadLiveLayers() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.rainviewer.com/public/weather-maps.json'),
      );
      if (response.statusCode != 200) {
        throw Exception('Radar tidak dapat dimuat');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final host = data['host'] as String;
      final radar = (data['radar'] as Map<String, dynamic>)['past'] as List;
      final satellites =
          (data['satellite'] as Map<String, dynamic>)['past'] as List?;

      final radarFrame = radar.last as Map<String, dynamic>;
      final radarPath = radarFrame['path'] as String;
      final satelliteFrame =
          satellites == null || satellites.isEmpty
              ? null
              : satellites.last as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        _radarUrl =
            '$host$radarPath/256/{z}/{x}/{y}/2/1_1.png';
        _cloudUrl =
            satelliteFrame == null
                ? null
                : '$host${satelliteFrame['path']}/256/{z}/{x}/{y}/0/0_1.png';
        _updatedAt = DateTime.fromMillisecondsSinceEpoch(
          (radarFrame['time'] as int) * 1000,
          isUtc: true,
        ).add(const Duration(hours: 7));
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Peta radar sedang tidak tersedia.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final overlayUrl = _selectedLayer == _RadarLayer.rain
        ? _radarUrl
        : _cloudUrl;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Peta Radar Bandung Raya',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Cuaca langsung · RainViewer',
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Hujan'),
                  selected: _selectedLayer == _RadarLayer.rain,
                  onSelected: (_) =>
                      setState(() => _selectedLayer = _RadarLayer.rain),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Awan'),
                  selected: _selectedLayer == _RadarLayer.clouds,
                  onSelected: (_) =>
                      setState(() => _selectedLayer = _RadarLayer.clouds),
                ),
                const Spacer(),
                IconButton(
                  tooltip: _showBoundary ? 'Sembunyikan batas' : 'Tampilkan batas',
                  onPressed: () =>
                      setState(() => _showBoundary = !_showBoundary),
                  icon: Icon(
                    _showBoundary
                        ? Icons.layers_rounded
                        : Icons.layers_outlined,
                  ),
                ),
              ],
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final mapHeight = constraints.maxWidth * 3 / 4;
              return SizedBox(
                height: mapHeight,
                child: Stack(
                  children: [
                    FlutterMap(
                      options: const MapOptions(
                        initialCenter: LatLng(-6.90, 107.61),
                        initialZoom: 9.2,
                        minZoom: 8,
                        maxZoom: 12,
                      ),
                      children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.bandungweather.app',
                      tileBuilder: (context, tileWidget, tile) => ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0, 0, 0, 1, 0,
                        ]),
                        child: tileWidget,
                      ),
                    ),
                    PolygonLayer(
                      polygons: [
                        Polygon(
                          points: _focusPolygon,
                          color: const Color(0xCC123E78),
                          borderColor: const Color(0xFF65B8FF),
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),
                    if (overlayUrl != null)
                      Opacity(
                        opacity: 0.72,
                        child: TileLayer(
                          urlTemplate: overlayUrl,
                          userAgentPackageName: 'com.bandungweather.app',
                          tileBounds: _bandungRaya,
                          maxNativeZoom: 12,
                        ),
                      ),
                    if (_showBoundary)
                      PolygonLayer(
                        polygons: [
                          Polygon(
                            points: _focusPolygon,
                            color: Colors.transparent,
                            borderColor: scheme.primary,
                            borderStrokeWidth: 2,
                          ),
                        ],
                      ),
                      ],
                    ),
                    if (_error != null)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                const Icon(Icons.brightness_1, size: 8, color: Colors.green),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _updatedAt == null
                        ? 'Memuat data radar…'
                        : 'Terakhir: ${TimeOfDay.fromDateTime(_updatedAt!).format(context)} WIB',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                IconButton(
                  tooltip: 'Muat ulang radar',
                  onPressed: _loadLiveLayers,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
